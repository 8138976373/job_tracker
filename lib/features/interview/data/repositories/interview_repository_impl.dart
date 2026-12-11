import '../../domain/entities/interview_question.dart';
import '../../domain/repositories/interview_repository.dart';
import '../datasources/interview_remote_data_source.dart';

final class InterviewRepositoryImpl implements InterviewRepository {
  const InterviewRepositoryImpl(this._dataSource);
  final InterviewRemoteDataSource _dataSource;

  @override
  Future<InterviewCatalog> getQuestions({
    InterviewCategory? category,
    InterviewLevel? level,
    InterviewRole? role,
    String? topic,
    String? frequency,
    String? search,
  }) => _dataSource.fetchQuestions(
    category: category,
    level: level,
    role: role,
    topic: topic,
    frequency: frequency,
    search: search,
  );
}
