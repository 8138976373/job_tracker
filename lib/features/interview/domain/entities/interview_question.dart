enum InterviewLevel {
  junior('JUNIOR', 'Junior'),
  senior('SENIOR', 'Senior');

  const InterviewLevel(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static InterviewLevel fromApi(String? value) =>
      value?.toUpperCase() == 'SENIOR'
          ? InterviewLevel.senior
          : InterviewLevel.junior;
}

enum InterviewRole {
  se1('SE1', 'SE1', 'Junior'),
  se2('SE2', 'SE2', 'Mid-Level'),
  se3('SE3', 'SE3', 'Senior');

  const InterviewRole(this.apiValue, this.code, this.subtitle);
  final String apiValue;
  final String code;
  final String subtitle;

  String get fullLabel => '$code · $subtitle';

  static InterviewRole fromApi(String? value) => switch (value?.toUpperCase()) {
    'SE2' => InterviewRole.se2,
    'SE3' => InterviewRole.se3,
    _ => InterviewRole.se1,
  };
}

enum InterviewCategory {
  javaSpringBoot('JAVA_SPRING_BOOT', 'Java & Spring Boot'),
  dsaLeetcode('DSA_LEETCODE', 'Coding & LeetCode'),
  kotlinAndroid('KOTLIN_ANDROID', 'Kotlin & Android'),
  nodeJs('NODE_JS', 'Node.js'),
  react('REACT', 'React'),
  sql('SQL', 'SQL & Databases'),
  reasoning('REASONING', 'Reasoning & System Thinking');

  const InterviewCategory(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static InterviewCategory fromApi(String? value) =>
      switch (value?.toUpperCase()) {
        'DSA_LEETCODE' => InterviewCategory.dsaLeetcode,
        'KOTLIN_ANDROID' => InterviewCategory.kotlinAndroid,
        'NODE_JS' => InterviewCategory.nodeJs,
        'REACT' => InterviewCategory.react,
        'SQL' => InterviewCategory.sql,
        'REASONING' => InterviewCategory.reasoning,
        _ => InterviewCategory.javaSpringBoot,
      };
}

class InterviewCategorySummary {
  const InterviewCategorySummary({
    required this.category,
    required this.label,
    required this.count,
  });

  final InterviewCategory category;
  final String label;
  final int count;
}

class InterviewQuestion {
  const InterviewQuestion({
    required this.id,
    required this.category,
    required this.level,
    required this.role,
    required this.topic,
    required this.frequency,
    required this.askedIn,
    required this.question,
    required this.hints,
    required this.answer,
    required this.keyPoints,
    this.codeExample,
  });

  final String id;
  final InterviewCategory category;
  final InterviewLevel level;
  final InterviewRole role;
  final String topic;
  final String frequency;
  final String askedIn;
  final String question;
  final List<String> hints;
  final String answer;
  final List<String> keyPoints;
  final String? codeExample;

  bool get isVeryCommon => frequency.toUpperCase() == 'VERY_COMMON';
}

class InterviewCatalog {
  const InterviewCatalog({
    required this.questions,
    required this.topics,
    required this.categories,
    required this.totalCount,
    required this.juniorCount,
    required this.seniorCount,
    required this.se1Count,
    required this.se2Count,
    required this.se3Count,
    required this.veryCommonCount,
  });

  final List<InterviewQuestion> questions;
  final List<String> topics;
  final List<InterviewCategorySummary> categories;
  final int totalCount;
  final int juniorCount;
  final int seniorCount;
  final int se1Count;
  final int se2Count;
  final int se3Count;
  final int veryCommonCount;
}
