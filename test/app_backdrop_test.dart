import 'package:educ_app/widgets/app_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpBackdrop(
  WidgetTester tester, {
  required ThemeData theme,
  bool forceDark = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: AppBackdrop(forceDark: forceDark)),
    ),
  );
}

Finder _pattern() => find.descendant(
  of: find.byType(AppBackdrop),
  matching: find.byType(CustomPaint),
);

void main() {
  testWidgets('light mode paints the white lattice backdrop', (tester) async {
    await _pumpBackdrop(tester, theme: ThemeData.light());
    expect(_pattern(), findsOneWidget);
  });

  testWidgets('dark mode keeps the plain blue night-sky backdrop', (
    tester,
  ) async {
    await _pumpBackdrop(tester, theme: ThemeData.dark());
    expect(_pattern(), findsNothing);
  });

  testWidgets('the avatar studio can force the dark canvas', (tester) async {
    await _pumpBackdrop(tester, theme: ThemeData.light(), forceDark: true);
    expect(_pattern(), findsNothing);
  });
}
