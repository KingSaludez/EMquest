import 'package:educ_app/data/quest_content.dart';
import 'package:educ_app/models/models.dart';
import 'package:educ_app/screens/student/quest_map_screen.dart';
import 'package:educ_app/screens/student/quest_week_screen.dart';
import 'package:educ_app/screens/student/quiz_runner_screen.dart';
import 'package:educ_app/screens/student/student_dashboard.dart';
import 'package:educ_app/services/auth_service.dart';
import 'package:educ_app/services/quest_progress.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _seedStudent() async {
  SharedPreferences.setMockInitialValues({});
  await AppStore.instance.init();
  AuthService.instance.current = AppStore.instance.accounts.firstWhere(
    (a) => a.username == 'student1',
  );
}

void main() {
  test('campaign contains 8 weeks, 43 questions, and the final task', () {
    expect(kQuestWeeks, hasLength(8));
    expect(kQuestLessons, hasLength(8));
    expect(kQuestAssessments, hasLength(8));

    final questionCount = kQuestAssessments.fold<int>(
      0,
      (sum, assessment) => sum + assessment.questions.length,
    );
    expect(questionCount, 43);

    final lessonIds = kQuestLessons.map((l) => l.id).toSet();
    final assessmentIds = kQuestAssessments.map((a) => a.id).toSet();
    final weekIds = kQuestWeeks.map((w) => w.id).toSet();
    expect(lessonIds, hasLength(kQuestLessons.length));
    expect(assessmentIds, hasLength(kQuestAssessments.length));
    expect(weekIds, hasLength(kQuestWeeks.length));
    for (final week in kQuestWeeks) {
      expect(lessonIds, contains(week.lessonId));
      expect(assessmentIds, contains(week.assessmentId));
    }

    for (final assessment in kQuestAssessments) {
      expect(assessment.questions, isNotEmpty);
      for (final question in assessment.questions) {
        expect(question.options, hasLength(4));
        expect(question.correctIndex, inInclusiveRange(0, 3));
      }
    }

    final finalTask = kQuestWeeks.last.finalTask;
    expect(finalTask, isNotNull);
    expect(finalTask!.blankCount, 4);
    expect(finalTask.pointsFor(finalTask.answers), 2);
    expect(
      finalTask.pointsFor([
        finalTask.answers[0],
        finalTask.answers[1],
        'Sound',
        'Solid only',
      ]),
      1,
    );
    expect(finalTask.pointsFor(List.filled(4, null)), 0);
  });

  test('80% mastery unlocks the next week', () async {
    await _seedStudent();
    final student = AuthService.instance.current!;

    var progress = questProgressFor(student.id);
    expect(questWeekUnlocked(progress, 1), isFalse);

    await AppStore.instance.addProgress(
      ProgressEntry(
        id: 'quest-test-1',
        studentId: student.id,
        activityTitle: 'Week 1 · EM Spectrum Mission',
        kind: 'solo',
        score: 4,
        total: 5,
        when: DateTime.now(),
        activityId: 'quest-w1',
      ),
    );

    progress = questProgressFor(student.id);
    expect(progress.first.mastered, isTrue);
    expect(questWeekUnlocked(progress, 1), isTrue);
    expect(questWeekUnlocked(progress, 2), isFalse);
  });

  testWidgets('campaign map and week 1 fit a portrait phone', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seedStudent();

    await tester.pumpWidget(const MaterialApp(home: QuestMapScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('WEEK 1'), 250);
    expect(find.text('WEEK 1'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('WEEK 2'), 250);
    expect(find.text('WEEK 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(home: QuestWeekScreen(week: kQuestWeeks.first)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Learn · Open lesson'), 250);
    expect(find.text('Learn · Open lesson'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Explore · Locked'), 250);
    expect(find.text('Explore · Locked'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('week 8 final task adds bonus points and earns its badge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seedStudent();
    final student = AuthService.instance.current!;
    final task = kQuestWeeks.last.finalTask!;

    await tester.pumpWidget(
      MaterialApp(
        home: QuizRunnerScreen(
          title: 'Week 8 test mission',
          questions: const [
            QuizQuestion(
              question: 'What is 2 + 2?',
              options: ['1', '2', '3', '4'],
              correctIndex: 3,
              explanation: 'Two plus two is four.',
            ),
          ],
          mode: RunnerMode.solo,
          mateNames: const [],
          activityId: 'quest-test-final',
          badgeName: 'Test Badge',
          finalTask: task,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final answerButton = find.widgetWithText(OutlinedButton, '4');
    await tester.ensureVisible(answerButton);
    await tester.pumpAndSettle();
    await tester.tap(answerButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();
    expect(find.text('Final Sentence Completion'), findsOneWidget);

    for (var i = 0; i < task.answers.length; i++) {
      final dropdown = find.byType(DropdownButton<String>).at(i);
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(task.answers[i]).last);
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'layout exception after selecting blank $i',
      );
    }

    await tester.scrollUntilVisible(find.text('Check my answers'), 200);
    await tester.tap(find.text('Check my answers'));
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'layout exception after checking answers',
    );
    expect(find.text('2 / 2 bonus points'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('See final results'), 200);
    await tester.tap(find.text('See final results'));
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'layout exception after final results',
    );

    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Badge unlocked!'), findsOneWidget);
    expect(find.text('Test Badge'), findsOneWidget);

    final entries = AppStore.instance.progressFor(student.id);
    expect(entries.first.activityId, 'quest-test-final');
    expect(entries.first.score, 3);
    expect(entries.first.total, 3);
  });

  testWidgets('quest results fit when mastery is not reached', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seedStudent();

    await tester.pumpWidget(
      const MaterialApp(
        home: QuizRunnerScreen(
          title: 'Week 1 test mission',
          questions: [
            QuizQuestion(
              question: 'Pick the wrong answer.',
              options: ['Short', 'A much longer wrong answer for testing'],
              correctIndex: 0,
              explanation: 'The first option is correct.',
            ),
          ],
          mode: RunnerMode.solo,
          mateNames: [],
          activityId: 'quest-w1',
          badgeName: 'EM Spectrum Explorer',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final wrong = find.widgetWithText(
      OutlinedButton,
      'A much longer wrong answer for testing',
    );
    await tester.ensureVisible(wrong);
    await tester.pumpAndSettle();
    await tester.tap(wrong);
    await tester.pumpAndSettle();
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Badge locked'), findsOneWidget);
    expect(find.text('Mastery target: 80%'), findsOneWidget);
  });

  test('quest stages are stored per student and week', () async {
    await _seedStudent();
    final student = AuthService.instance.current!;
    const weekId = 'quest-w1';

    expect(
      AppStore.instance.isQuestStageComplete(student.id, weekId, 'learn'),
      isFalse,
    );
    await AppStore.instance.completeQuestStage(student.id, weekId, 'learn');
    expect(
      AppStore.instance.isQuestStageComplete(student.id, weekId, 'learn'),
      isTrue,
    );
    expect(
      AppStore.instance.isQuestStageComplete(student.id, weekId, 'explore'),
      isFalse,
    );

    await AppStore.instance.completeQuestStage(student.id, weekId, 'learn');
    expect(AppStore.instance.questStagesFor(student.id, weekId), {'learn'});
  });

  testWidgets('dashboard stays locked until week 1 is mastered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seedStudent();
    final student = AuthService.instance.current!;

    await tester.pumpWidget(const MaterialApp(home: StudentDashboard()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(find.text('LEARN'), 250);
    await tester.tap(find.text('LEARN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Complete Week 1 to unlock Learn.'), findsOneWidget);

    await AppStore.instance.addProgress(
      ProgressEntry(
        id: 'quest-dashboard-unlock',
        studentId: student.id,
        activityTitle: 'Week 1 · EM Spectrum Mission',
        kind: 'solo',
        score: 4,
        total: 5,
        when: DateTime.now(),
        activityId: 'quest-w1',
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: StudentDashboard(key: ValueKey('unlocked-dashboard')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(find.text('LEARN'), 250);
    await tester.tap(find.text('LEARN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Lessons'), findsOneWidget);
  });
}
