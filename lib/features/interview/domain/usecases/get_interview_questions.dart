import '../entities/interview_question.dart';
import '../repositories/interview_repository.dart';

final class GetInterviewQuestions {
  const GetInterviewQuestions(this._repository);
  final InterviewRepository _repository;

  Future<InterviewCatalog> call({
    InterviewCategory? category,
    InterviewLevel? level,
    InterviewRole? role,
    String? topic,
    String? frequency,
    String? search,
  }) => _repository.getQuestions(
    category: category,
    level: level,
    role: role,
    topic: topic,
    frequency: frequency,
    search: search,
  );
}
