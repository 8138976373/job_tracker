import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'token_store.dart';

const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

String get apiBaseUrl {
  if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8081/api/v1'
      : 'http://localhost:8081/api/v1';
}

final class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

final class ApiClient {
  ApiClient({required TokenStore tokenStore, Dio? dio})
    : _tokenStore = tokenStore,
      dio = dio ?? Dio() {
    this.dio.options = BaseOptions(
      baseUrl: _validatedBaseUrl(apiBaseUrl),
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      followRedirects: false,
      headers: const {'Accept': 'application/json'},
    );
    this.dio.interceptors.add(_AuthInterceptor(this));
  }

  final TokenStore _tokenStore;
  final Dio dio;
  Future<void>? _refreshing;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);
  Future<dynamic> post(String path, {Object? body}) =>
      _request('POST', path, body: body);
  Future<dynamic> put(String path, {Object? body}) =>
      _request('PUT', path, body: body);
  Future<void> delete(String path) async {
    await _request('DELETE', path);
  }

  Future<dynamic> _request(String method, String path,
      {Object? body, Map<String, String>? query}) async {
    if (Uri.parse(path).hasScheme || path.startsWith('/') || path.contains('..')) {
      throw ArgumentError('Only relative API paths are permitted.');
    }
    try {
      final response = await dio.request<dynamic>(path,
          data: body,
          queryParameters: query,
          options: Options(
            method: method,
            extra: path == 'auth/login' || path == 'auth/register'
                ? const {'skipAuthRefresh': true}
                : null,
          ));
      return response.data;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> _refresh(String? rejectedToken) {
    if (_refreshing != null) return _refreshing!;
    final future = _performRefresh(rejectedToken);
    _refreshing = future;
    return future.whenComplete(() => _refreshing = null);
  }

  Future<void> _performRefresh(String? rejectedToken) async {
    final refreshToken = await _tokenStore.readRefreshToken();
    final currentAccess = await _tokenStore.readToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiException('Your session expired. Sign in again.', statusCode: 401);
    }
    if (rejectedToken != null && currentAccess != rejectedToken) return;
    try {
      // Expected backend contract: {accessToken, refreshToken, expiresAt}.
      final response = await dio.post<dynamic>(
        'auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuthRefresh': true}, headers: {'Authorization': null}),
      );
      final payload = response.data;
      if (payload is! Map || payload['accessToken'] is! String || payload['refreshToken'] is! String) {
        throw const ApiException('Invalid token refresh response.', statusCode: 502);
      }
      await _tokenStore.writeTokens(
        accessToken: payload['accessToken'] as String,
        refreshToken: payload['refreshToken'] as String,
      );
    } on DioException catch (error) {
      if ([401, 403].contains(error.response?.statusCode)) await _tokenStore.clear();
      throw _toApiException(error);
    }
  }

  ApiException _toApiException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    final detail = data is Map ? (data['detail'] ?? data['message']) : null;
    final message = detail is String && detail.isNotEmpty
        ? detail
        : status == 401
        ? 'Your session expired. Sign in again.'
        : status == 403
        ? 'You do not have permission to do that.'
        : status == 404
        ? 'That job application could not be found.'
        : status == 409
        ? 'This record changed. Refresh it and try again.'
        : status == 422
        ? 'Some of the information needs attention.'
        : status != null && status >= 500
        ? 'The service is having trouble. Try again shortly.'
        : error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout
        ? 'The server took too long to respond. Please try again.'
        : error.response == null
        ? 'Could not connect to the server. Check your connection and API address.'
        : 'The request could not be completed. (${status ?? 0})';
    return ApiException(message, statusCode: status);
  }

  static String _validatedBaseUrl(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment ||
        (uri.scheme != 'https' && !(uri.scheme == 'http' && !kReleaseMode &&
          const ['localhost', '127.0.0.1', '10.0.2.2', '::1'].contains(uri.host)))) {
      throw const ApiException('Use an HTTPS API address. Local HTTP is allowed only in debug builds.', statusCode: 0);
    }
    final path = uri.path.replaceAll(RegExp(r'/+$'), '');
    if (!path.endsWith('/api/v1')) throw const ApiException('The API address must end with /api/v1.', statusCode: 0);
    return uri.replace(path: '$path/').toString();
  }
}

final class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this.client);
  final ApiClient client;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final token = await client._tokenStore.readToken();
      if (token != null && token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || options.extra['skipAuthRefresh'] == true || options.extra['retried'] == true) {
      handler.next(err);
      return;
    }
    try {
      final oldToken = options.headers['Authorization']?.toString().replaceFirst('Bearer ', '');
      await client._refresh(oldToken);
      options.extra['retried'] = true;
      final token = await client._tokenStore.readToken();
      if (token == null || token.isEmpty) throw const ApiException('Your session expired. Sign in again.', statusCode: 401);
      options.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await client.dio.fetch<dynamic>(options));
    } catch (error) {
      handler.reject(error is DioException ? error : DioException(requestOptions: options, error: error));
    }
  }
}
