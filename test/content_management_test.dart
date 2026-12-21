import 'package:educ_app/models/models.dart';
import 'package:educ_app/screens/teacher/manage_assessments_screen.dart';
import 'package:educ_app/screens/teacher/manage_challenges_screen.dart';
import 'package:educ_app/screens/teacher/manage_lessons_screen.dart';
import 'package:educ_app/screens/teacher/lesson_editor_screen.dart';
import 'package:educ_app/screens/teacher/groups_screen.dart';
import 'package:educ_app/screens/teacher/manage_students_screen.dart';
import 'package:educ_app/services/auth_service.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _seedTeacher() async {
  SharedPreferences.setMockInitialValues({});
  await AppStore.instance.init();
  AuthService.instance.current = AppStore.instance.accounts.firstWhere(
    (a) => a.username == 'teacher',
  );
}

void main() {
  testWidgets('teacher edits a lesson title and keeps it saved', (
    tester,
  ) async {
    await _seedTeacher();
    await tester.pumpWidget(const MaterialApp(home: ManageLessonsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit lesson'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Edited Electric Charge',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(AppStore.instance.lessons.first.title, 'Edited Electric Charge');
    expect(find.text('Edited Electric Charge'), findsOneWidget);
  });

  testWidgets('teacher can delete a built-in lesson', (tester) async {
    await _seedTeacher();
    final before = AppStore.instance.lessons.length;
    await tester.pumpWidget(const MaterialApp(home: ManageLessonsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete lesson?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(AppStore.instance.lessons.length, before - 1);
  });

  testWidgets('teacher edits a practice drill', (tester) async {
    await _seedTeacher();
    await tester.pumpWidget(const MaterialApp(home: ManageChallengesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit practice drill'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Edited Drill');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(AppStore.instance.challenges.first.title, 'Edited Drill');
  });

  testWidgets('practice drill dialog fits a portrait phone', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _seedTeacher();
    await tester.pumpWidget(const MaterialApp(home: ManageChallengesScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New drill'));
    await tester.pumpAndSettle();

    expect(find.text('New practice drill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher deletes a quiz', (tester) async {
    await _seedTeacher();
    final before = AppStore.instance.assessments.length;
    await tester.pumpWidget(const MaterialApp(home: ManageAssessmentsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete quiz?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(AppStore.instance.assessments.length, before - 1);
  });

  testWidgets('teacher lesson editor exposes image and video pickers', (
    tester,
  ) async {
    await _seedTeacher();
    final lesson = AppStore.instance.lessons.first;
    await tester.pumpWidget(
      MaterialApp(home: LessonEditorScreen(lesson: lesson)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add image'), findsWidgets);
    expect(find.text('Add video'), findsWidgets);
    expect(
      find.text('Images and videos upload to EMQuest cloud storage.'),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher edits and deletes a group', (tester) async {
    await _seedTeacher();
    final students = AppStore.instance.students.take(2).toList();
    await AppStore.instance.addGroup(
      Group(
        id: 'group-test',
        name: 'Team Test',
        memberIds: students.map((s) => s.id).toList(),
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: GroupsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Team Test'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Team Edited');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(AppStore.instance.groups.first.name, 'Team Edited');

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(AppStore.instance.groups, isEmpty);
  });

  testWidgets('teacher can view a local student password', (tester) async {
    await _seedTeacher();
    await tester.pumpWidget(const MaterialApp(home: GroupsScreen()));
    await tester.pumpAndSettle();

    final eye = find.byIcon(Icons.visibility_outlined).first;
    await tester.ensureVisible(eye);
    await tester.tap(eye);
    await tester.pumpAndSettle();

    expect(find.text('quest123'), findsOneWidget);
  });

  testWidgets('teacher creates, edits, and deletes a student account', (
    tester,
  ) async {
    await _seedTeacher();
    await tester.pumpWidget(const MaterialApp(home: ManageStudentsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New student'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'New Student');
    await tester.enterText(find.byType(TextField).at(1), 'newstudent');
    await tester.enterText(find.byType(TextField).at(2), 'secret1');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    final created = AppStore.instance.accounts.firstWhere(
      (a) => a.username == 'newstudent',
    );
    expect(created.progressPoints, 50);

    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Renamed Student');
    await tester.enterText(find.byType(TextField).at(2), 'secret2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final edited = AppStore.instance.accounts.firstWhere(
      (a) => a.username == 'newstudent',
    );
    expect(edited.displayName, 'Renamed Student');
    expect(edited.password, 'secret2');

    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(
      AppStore.instance.accounts.any((a) => a.username == 'newstudent'),
      isFalse,
    );
  });
}
