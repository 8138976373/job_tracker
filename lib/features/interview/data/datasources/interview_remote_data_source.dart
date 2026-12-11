import '../../../../core/network/api_client.dart';
import '../../domain/entities/interview_question.dart';
import '../models/interview_question_model.dart';

final class InterviewRemoteDataSource {
  const InterviewRemoteDataSource(this._apiClient);
  final ApiClient _apiClient;

  Future<InterviewCatalogModel> fetchQuestions({
    InterviewCategory? category,
    InterviewLevel? level,
    InterviewRole? role,
    String? topic,
    String? frequency,
    String? search,
  }) async {
    final query = <String, String>{};
    if (category != null) query['category'] = category.apiValue;
    if (level != null) query['level'] = level.apiValue;
    if (role != null) query['role'] = role.apiValue;
    if (topic != null && topic.trim().isNotEmpty) query['topic'] = topic.trim();
    if (frequency != null && frequency.trim().isNotEmpty) {
      query['frequency'] = frequency.trim();
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final payload = await _apiClient.get(
      'interview-questions',
      query: query.isEmpty ? null : query,
    );
    return InterviewCatalogModel.fromJson(
      Map<String, dynamic>.from(payload as Map),
    );
  }
}
