import '../entities/interview_question.dart';

abstract interface class InterviewRepository {
  Future<InterviewCatalog> getQuestions({
    InterviewCategory? category,
    InterviewLevel? level,
    InterviewRole? role,
    String? topic,
    String? frequency,
    String? search,
  });
}
