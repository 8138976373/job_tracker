abstract interface class TokenStore {
  Future<String?> readToken();
  Future<String?> readRefreshToken();
  Future<String?> readUserId();
  Future<String?> readEmail();
  Future<String?> readExpiry();
  Future<void> writeSession({
    required String token,
    required String userId,
    required String email,
    required String expiresAt,
    String? refreshToken,
  });
  Future<void> writeTokens({required String accessToken, required String refreshToken});
  Future<void> clear();
}
