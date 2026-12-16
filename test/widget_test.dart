import 'package:educ_app/main.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Full workflow: welcome → login → student dashboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.init();

    await tester.pumpWidget(const EmQuestApp());
    await tester.pump(const Duration(milliseconds: 100));

    // Welcome screen with the artwork background.
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);

    // Into login.
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Student Login'), findsOneWidget);
    expect(find.text('Teacher Login'), findsOneWidget);

    // Sign in as a demo student.
    await tester.enterText(find.byType(TextFormField).at(0), 'student1');
    await tester.enterText(find.byType(TextFormField).at(1), 'quest123');
    await tester.tap(find.text('LOG IN'));
    await tester.pump(const Duration(seconds: 1)); // simulated network
    // The dashboard character floats forever, so pump instead of settle.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('student1'), findsOneWidget);
    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('ASSESSMENT'), findsOneWidget);
    expect(find.text('PRACTICE'), findsOneWidget);
    expect(find.text('SIMULATION'), findsOneWidget);
  });

  testWidgets('Teacher login lands on teacher dashboard', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.init();

    await tester.pumpWidget(const EmQuestApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Teacher Login'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'teacher');
    await tester.enterText(find.byType(TextFormField).at(1), 'quest123');
    await tester.tap(find.text('LOG IN'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Teacher Dashboard'), findsOneWidget);
    expect(find.text('Manage lessons'), findsOneWidget);
    expect(find.text('Manage groups'), findsOneWidget);
    expect(find.text('View scores & reports'), findsOneWidget);
  });
}
