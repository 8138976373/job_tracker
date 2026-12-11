import '../../domain/entities/interview_question.dart';

final class InterviewQuestionModel extends InterviewQuestion {
  const InterviewQuestionModel({
    required super.id,
    required super.category,
    required super.level,
    required super.role,
    required super.topic,
    required super.frequency,
    required super.askedIn,
    required super.question,
    required super.hints,
    required super.answer,
    required super.keyPoints,
    super.codeExample,
  });

  factory InterviewQuestionModel.fromJson(Map<String, dynamic> json) =>
      InterviewQuestionModel(
        id: json['id']?.toString() ?? '',
        category: InterviewCategory.fromApi(json['category']?.toString()),
        level: InterviewLevel.fromApi(json['level']?.toString()),
        role: InterviewRole.fromApi(json['role']?.toString()),
        topic: json['topic']?.toString() ?? 'Spring Boot',
        frequency: json['frequency']?.toString() ?? 'COMMON',
        askedIn:
            json['askedIn']?.toString() ?? 'LinkedIn · Real Interview Rounds',
        question: json['question']?.toString() ?? '',
        hints: _stringList(json['hints']),
        answer: json['answer']?.toString() ?? '',
        keyPoints: _stringList(json['keyPoints']),
        codeExample: json['codeExample']?.toString(),
      );

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value
        .map((item) => item?.toString() ?? '')
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}

final class InterviewCatalogModel extends InterviewCatalog {
  const InterviewCatalogModel({
    required super.questions,
    required super.topics,
    required super.categories,
    required super.totalCount,
    required super.juniorCount,
    required super.seniorCount,
    required super.se1Count,
    required super.se2Count,
    required super.se3Count,
    required super.veryCommonCount,
  });

  factory InterviewCatalogModel.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'] as List? ?? const [];
    final rawTopics = json['topics'] as List? ?? const [];
    final rawCategories = json['categories'] as List? ?? const [];
    return InterviewCatalogModel(
      questions: rawQuestions
          .map(
            (item) => InterviewQuestionModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      topics: rawTopics
          .map((item) => item.toString())
          .where((item) => item.isNotEmpty)
          .toList(growable: false),
      categories: rawCategories
          .map((item) {
            final map = Map<String, dynamic>.from(item as Map);
            final cat = InterviewCategory.fromApi(map['code']?.toString());
            return InterviewCategorySummary(
              category: cat,
              label: map['label']?.toString() ?? cat.label,
              count: (map['count'] as num?)?.toInt() ?? 0,
            );
          })
          .toList(growable: false),
      totalCount: (json['totalCount'] as num?)?.toInt() ?? rawQuestions.length,
      juniorCount: (json['juniorCount'] as num?)?.toInt() ?? 0,
      seniorCount: (json['seniorCount'] as num?)?.toInt() ?? 0,
      se1Count: (json['se1Count'] as num?)?.toInt() ?? 0,
      se2Count: (json['se2Count'] as num?)?.toInt() ?? 0,
      se3Count: (json['se3Count'] as num?)?.toInt() ?? 0,
      veryCommonCount: (json['veryCommonCount'] as num?)?.toInt() ?? 0,
    );
  }
}
