import 'package:educ_app/screens/character_creator_page.dart';
import 'package:educ_app/screens/login_screen.dart';
import 'package:educ_app/screens/student/lessons_screen.dart';
import 'package:educ_app/screens/student/mode_screen.dart';
import 'package:educ_app/screens/student/practice_screen.dart';
import 'package:educ_app/screens/student/quest_map_screen.dart';
import 'package:educ_app/screens/student/quiz_runner_screen.dart';
import 'package:educ_app/screens/student/student_dashboard.dart';
import 'package:educ_app/screens/teacher/groups_screen.dart';
import 'package:educ_app/screens/teacher/manage_lessons_screen.dart';
import 'package:educ_app/screens/teacher/teacher_dashboard.dart';
import 'package:educ_app/screens/welcome_screen.dart';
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

Future<void> _check(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
}

void main() {
  testWidgets('small phone: core screens fit at 320x568', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seed(username: 'student1');
    for (final screen in <Widget>[
      const WelcomeScreen(),
      const LoginScreen(),
      const StudentDashboard(),
      const QuestMapScreen(),
      const LessonsScreen(),
      const PracticeScreen(),
      const PlayModeScreen(mode: ModeKind.duo),
      const PlayModeScreen(mode: ModeKind.group),
      const CharacterCreatorPage(),
    ]) {
      await _check(tester, screen);
    }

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

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await _seed(username: 'teacher');
    for (final screen in <Widget>[
      const TeacherDashboard(),
      const ManageLessonsScreen(),
      const GroupsScreen(),
    ]) {
      await _check(tester, screen);
    }
  });
}
