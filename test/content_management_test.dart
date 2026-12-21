import 'package:educ_app/screens/teacher/manage_assessments_screen.dart';
import 'package:educ_app/screens/teacher/manage_challenges_screen.dart';
import 'package:educ_app/screens/teacher/manage_lessons_screen.dart';
import 'package:educ_app/screens/teacher/lesson_editor_screen.dart';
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

  testWidgets('teacher adds image and video media to a lesson section', (
    tester,
  ) async {
    await _seedTeacher();
    final lesson = AppStore.instance.lessons.first;
    await tester.pumpWidget(
      MaterialApp(home: LessonEditorScreen(lesson: lesson)),
    );
    await tester.pumpAndSettle();

    final imageField = find.widgetWithText(TextField, 'Image URL (optional)');
    final videoField = find.widgetWithText(TextField, 'Video URL (optional)');
    expect(imageField, findsWidgets);
    expect(videoField, findsWidgets);

    await tester.enterText(imageField.first, 'https://example.com/diagram.png');
    await tester.enterText(videoField.first, 'https://example.com/video');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = AppStore.instance.lessons.first.sections.first;
    expect(saved.imageUrl, 'https://example.com/diagram.png');
    expect(saved.videoUrl, 'https://example.com/video');
  });
}
