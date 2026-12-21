import 'package:educ_app/models/models.dart';
import 'package:educ_app/screens/student/mode_screen.dart';
import 'package:educ_app/screens/student/quiz_runner_screen.dart';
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

    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pump();

    expect(find.text('Next question'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
