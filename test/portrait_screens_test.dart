import 'package:educ_app/screens/student/lessons_screen.dart';
import 'package:educ_app/screens/student/mode_screen.dart';
import 'package:educ_app/screens/student/practice_screen.dart';
import 'package:educ_app/screens/student/quiz_runner_screen.dart';
import 'package:educ_app/screens/student/scores_screen.dart';
import 'package:educ_app/screens/teacher/groups_screen.dart';
import 'package:educ_app/screens/teacher/manage_assessments_screen.dart';
import 'package:educ_app/screens/teacher/manage_challenges_screen.dart';
import 'package:educ_app/screens/teacher/manage_lessons_screen.dart';
import 'package:educ_app/screens/teacher/assessment_builder_screen.dart';
import 'package:educ_app/screens/teacher/lesson_editor_screen.dart';
import 'package:educ_app/screens/teacher/monitor_screen.dart';
import 'package:educ_app/screens/teacher/reports_screen.dart';
import 'package:educ_app/screens/teacher/teacher_dashboard.dart';
import 'package:educ_app/services/auth_service.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _seed({required String username}) async {
  SharedPreferences.setMockInitialValues({});
  await AppStore.instance.init();
  AuthService.instance.current = AppStore.instance.accounts.firstWhere(
    (a) => a.username == username,
  );
}

/// Pumps one screen on a phone-sized surface and fails if it overflows.
Future<void> _check(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pump(const Duration(milliseconds: 250));
  expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
}

void main() {
  testWidgets('portrait phone: every student screen fits', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seed(username: 'student1');

    for (final screen in <Widget>[
      const LessonsScreen(),
      const PracticeScreen(),
      const ScoresScreen(),
      const PlayModeScreen(mode: ModeKind.duo),
      const PlayModeScreen(mode: ModeKind.group),
    ]) {
      await _check(tester, screen);
    }

    // Lesson reader with a real lesson.
    final lessons = AppStore.instance.lessons;
    if (lessons.isNotEmpty) {
      await _check(
        tester,
        LessonReaderScreen(lesson: lessons.first, lessons: lessons, index: 0),
      );
    }

    // Live quiz runner (duo mode with a simulated partner).
    final assessment = AppStore.instance.assessments.firstWhere(
      (a) => a.enabled,
    );
    await _check(
      tester,
      QuizRunnerScreen(
        title: assessment.title,
        questions: assessment.questions,
        mode: RunnerMode.duo,
        mateNames: const ['student2'],
      ),
    );

    // Unmount so the quiz countdown timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait phone: every teacher screen fits', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seed(username: 'teacher');

    for (final screen in <Widget>[
      const TeacherDashboard(),
      const ManageLessonsScreen(),
      const LessonEditorScreen(),
      const ManageAssessmentsScreen(),
      const AssessmentBuilderScreen(),
      const ManageChallengesScreen(),
      const GroupsScreen(),
      const MonitorScreen(),
      const ReportsScreen(),
    ]) {
      await _check(tester, screen);
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
