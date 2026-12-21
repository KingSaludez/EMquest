import 'package:educ_app/screens/student/simulator_screen.dart';
import 'package:educ_app/screens/student/spectrum_lab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _surface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('field lab adds, deletes, resets, and places charges', (
    tester,
  ) async {
    _surface(tester, const Size(800, 420));
    await _pump(tester, const FieldExplorer());

    expect(find.text('2 charges'), findsOneWidget);
    expect(find.text('Field lines'), findsOneWidget);
    expect(find.text('Vectors'), findsOneWidget);

    await tester.tap(find.text('Add +'));
    await tester.pump();
    expect(find.text('3 charges'), findsOneWidget);

    final delete = find.byIcon(Icons.delete_outline);
    await tester.ensureVisible(delete);
    await tester.pump();
    await tester.tap(delete);
    await tester.pump();
    expect(find.text('2 charges'), findsOneWidget);

    final reset = find.byIcon(Icons.restart_alt);
    await tester.ensureVisible(reset);
    await tester.pump();
    await tester.tap(reset);
    await tester.pump();
    expect(find.text('2 charges'), findsOneWidget);

    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('field-canvas'))),
    );
    await tester.pump();
    expect(find.text('3 charges'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('field lab presets, probe release, and quest label work', (
    tester,
  ) async {
    _surface(tester, const Size(900, 460));
    await _pump(
      tester,
      const FieldExplorer(contextLabel: 'Week 4 · Field Finder'),
    );

    expect(find.text('Week 4 · Field Finder'), findsOneWidget);
    expect(
      find.textContaining('Drag the amber probe between opposite charges'),
      findsOneWidget,
    );

    await tester.tap(find.text('Presets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Like charges (+ / +)').last);
    await tester.pump();
    expect(
      find.textContaining('With like charges, find the spot'),
      findsOneWidget,
    );

    await tester.tap(find.text('Release probe'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Stop probe'), findsOneWidget);
    await tester.tap(find.text('Stop probe'));
    await tester.pump();
    expect(find.text('Release probe'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('field lab fits a compact landscape phone', (tester) async {
    _surface(tester, const Size(800, 360));
    await _pump(tester, const FieldExplorer());
    expect(tester.takeException(), isNull);
  });

  testWidgets('circuit lab shows live current and power', (tester) async {
    _surface(tester, const Size(800, 420));
    await _pump(tester, const OhmsLawBench());

    expect(find.text("Ohm's Law Bench"), findsOneWidget);
    expect(find.text('3.00 A'), findsWidgets);
    expect(find.text('36.0 W'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('circuit lab fits compact and portrait layouts', (tester) async {
    _surface(tester, const Size(800, 360));
    await _pump(tester, const OhmsLawBench());
    expect(tester.takeException(), isNull);

    _surface(tester, const Size(390, 844));
    await _pump(tester, const OhmsLawBench());
    expect(tester.takeException(), isNull);
  });

  testWidgets('spectrum lab combines sources and explains interference', (
    tester,
  ) async {
    _surface(tester, const Size(900, 500));
    await _pump(tester, const SpectrumLab());

    expect(find.text('Spectrum Lab'), findsOneWidget);
    expect(find.text('Combined field'), findsOneWidget);
    expect(find.text('Wave A'), findsOneWidget);
    expect(find.text('Wave B'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Out of phase'), 200);
    await tester.tap(find.text('Out of phase'));
    await tester.pump();
    expect(find.textContaining('Destructive interference'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Radio + Gamma'), 200);
    await tester.tap(find.text('Radio + Gamma'));
    await tester.pump();
    expect(find.textContaining('Different frequencies'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('spectrum lab fits a compact landscape phone', (tester) async {
    _surface(tester, const Size(800, 360));
    await _pump(tester, const SpectrumLab());
    expect(find.text('Spectrum Lab'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
