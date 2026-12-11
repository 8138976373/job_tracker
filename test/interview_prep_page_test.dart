import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobtrail/features/interview/domain/entities/interview_question.dart';
import 'package:jobtrail/features/interview/domain/repositories/interview_repository.dart';
import 'package:jobtrail/features/interview/domain/usecases/get_interview_questions.dart';
import 'package:jobtrail/features/interview/presentation/pages/interview_prep_page.dart';
import 'package:jobtrail/features/interview/presentation/providers/interview_view_model.dart';

class _FakeInterviewRepository implements InterviewRepository {
  @override
  Future<InterviewCatalog> getQuestions({
    InterviewCategory? category,
    InterviewLevel? level,
    InterviewRole? role,
    String? topic,
    String? frequency,
    String? search,
  }) async {
    const all = [
      InterviewQuestion(
        id: 'jr-1',
        category: InterviewCategory.javaSpringBoot,
        level: InterviewLevel.junior,
        role: InterviewRole.se1,
        topic: 'Spring Boot Fundamentals',
        frequency: 'VERY_COMMON',
        askedIn: 'LinkedIn · Java Backend Screening',
        question: 'What does @SpringBootApplication do?',
        hints: ['It combines three annotations.', 'Think about auto-config.'],
        answer:
            'It combines @SpringBootConfiguration, @EnableAutoConfiguration, and @ComponentScan.',
        keyPoints: ['Meta-annotation', 'Component scanning'],
      ),
      InterviewQuestion(
        id: 'dsa-1',
        category: InterviewCategory.dsaLeetcode,
        level: InterviewLevel.junior,
        role: InterviewRole.se1,
        topic: 'Two Pointers & Arrays',
        frequency: 'VERY_COMMON',
        askedIn: 'LeetCode #283 · LinkedIn Top Asked',
        question: 'Move All Zeroes to the End in-place',
        hints: ['Use two pointers: read and write.'],
        answer: 'Swap non-zero values forward with O(n) time and O(1) space.',
        keyPoints: ['O(n) time, O(1) space'],
      ),
      InterviewQuestion(
        id: 'sr-1',
        category: InterviewCategory.javaSpringBoot,
        level: InterviewLevel.senior,
        role: InterviewRole.se3,
        topic: 'Transactions & Internals',
        frequency: 'COMMON',
        askedIn: 'LinkedIn · Senior Backend Rounds',
        question: 'How does @Transactional work internally?',
        hints: ['Spring uses AOP proxies.'],
        answer: 'Spring wraps beans in JDK dynamic or CGLIB proxies.',
        keyPoints: ['Self-invocation bypasses proxy'],
      ),
    ];

    final inCategory = all
        .where((q) => category == null || q.category == category)
        .toList();
    final filtered = inCategory
        .where((q) => level == null || q.level == level)
        .where((q) => role == null || q.role == role)
        .where((q) => topic == null || q.topic == topic)
        .where(
          (q) =>
              frequency == null ||
              q.frequency.toUpperCase() == frequency.toUpperCase(),
        )
        .toList();

    return InterviewCatalog(
      questions: filtered,
      topics: inCategory.map((q) => q.topic).toSet().toList(),
      categories: const [
        InterviewCategorySummary(
          category: InterviewCategory.javaSpringBoot,
          label: 'Java & Spring Boot',
          count: 2,
        ),
        InterviewCategorySummary(
          category: InterviewCategory.dsaLeetcode,
          label: 'Coding & LeetCode',
          count: 1,
        ),
      ],
      totalCount: inCategory.length,
      juniorCount: inCategory
          .where((q) => q.level == InterviewLevel.junior)
          .length,
      seniorCount: inCategory
          .where((q) => q.level == InterviewLevel.senior)
          .length,
      se1Count: inCategory.where((q) => q.role == InterviewRole.se1).length,
      se2Count: inCategory.where((q) => q.role == InterviewRole.se2).length,
      se3Count: inCategory.where((q) => q.role == InterviewRole.se3).length,
      veryCommonCount: inCategory.where((q) => q.isVeryCommon).length,
    );
  }
}

void main() {
  testWidgets(
    'InterviewPrepPage opens More Tracks popup, switches to LeetCode, and filters by SE3',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = InterviewViewModel(
        getQuestions: GetInterviewQuestions(_FakeInterviewRepository()),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: InterviewPrepPage(viewModel: vm)),
        ),
      );
      await tester.pumpAndSettle();

      // Starts on Java & Spring Boot (2 questions)
      expect(find.text('What does @SpringBootApplication do?'), findsOneWidget);

      // Filter by SE3
      await tester.tap(find.text('SE3 (1)'));
      await tester.pumpAndSettle();
      expect(find.text('What does @SpringBootApplication do?'), findsNothing);
      expect(
        find.text('How does @Transactional work internally?'),
        findsOneWidget,
      );

      // Reset role to All and open More popup to switch to Coding & LeetCode
      await tester.tap(find.text('All (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('Languages, Tracks & Roles'), findsOneWidget);
      await tester.tap(find.text('Coding & LeetCode'));
      await tester.pumpAndSettle();

      expect(find.text('Move All Zeroes to the End in-place'), findsOneWidget);
      expect(find.text('What does @SpringBootApplication do?'), findsNothing);
    },
  );
}
