import 'package:educ_app/models/models.dart';
import 'package:educ_app/screens/student/mode_screen.dart';
import 'package:educ_app/screens/student/quiz_runner_screen.dart';
import 'package:educ_app/screens/student/team_ready_screen.dart';
import 'package:educ_app/services/auth_service.dart';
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
  testWidgets('a two-student team is guided from Group to Duo mode', (
    tester,
  ) async {
    await _seedStudent();
    final students = AppStore.instance.students.take(2).toList();
    await AppStore.instance.addGroup(
      Group(
        id: 'team-two',
        name: 'Team Two',
        memberIds: students.map((s) => s.id).toList(),
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(home: PlayModeScreen(mode: ModeKind.group)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('This team has 2 members'), findsOneWidget);
    expect(find.text('Switch to Duo Mode'), findsOneWidget);

    await tester.tap(find.text('Switch to Duo Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Duo Mode'), findsOneWidget);
    expect(find.text('Start duel'), findsWidgets);
  });

  testWidgets('duo quiz resolves as soon as the student answers', (
    tester,
  ) async {
    await _seedStudent();
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizRunnerScreen(
          title: 'Duo test',
          questions: [
            QuizQuestion(
              question: 'Pick A',
              options: ['A', 'B'],
              correctIndex: 0,
              explanation: 'A is correct.',
            ),
            QuizQuestion(
              question: 'Pick B',
              options: ['A', 'B'],
              correctIndex: 1,
            ),
          ],
          mode: RunnerMode.duo,
          mateNames: ['student2'],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('quiz-feed-panel')), findsOneWidget);

    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pump();

    expect(find.text('Next question'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('solo quiz hides the live answer feed panel', (tester) async {
    await _seedStudent();
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizRunnerScreen(
          title: 'Solo test',
          questions: [
            QuizQuestion(
              question: 'Pick A',
              options: ['A', 'B'],
              correctIndex: 0,
            ),
          ],
          mode: RunnerMode.solo,
          mateNames: [],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('quiz-feed-panel')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('team lobby counts down when everyone is ready', (tester) async {
    await _seedStudent();
    final students = AppStore.instance.students.take(2).toList();
    final group = Group(
      id: 'lobby-team',
      name: 'Lobby Team',
      memberIds: students.map((s) => s.id).toList(),
    );
    await AppStore.instance.addGroup(group);
    final assessment = AppStore.instance.assessments.firstWhere(
      (a) => a.enabled && a.questions.isNotEmpty,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TeamReadyScreen(
          group: group,
          assessment: assessment,
          mode: RunnerMode.duo,
          mateNames: [students[1].displayName],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(find.text('Starting in'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
