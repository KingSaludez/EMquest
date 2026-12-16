import 'package:educ_app/main.dart';
import 'package:educ_app/screens/character_creator_page.dart';
import 'package:educ_app/screens/student/profile_screen.dart';
import 'package:educ_app/screens/student/simulator_screen.dart';
import 'package:educ_app/screens/student/student_dashboard.dart';
import 'package:educ_app/services/auth_service.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _seed() async {
  SharedPreferences.setMockInitialValues({});
  await AppStore.instance.init();
  AuthService.instance.current = AppStore.instance.accounts.firstWhere(
    (a) => a.username == 'student1',
  );
}

/// Pretends the test surface is a phone. Flutter's test font is much wider
/// than the real one, so a layout that fits here also fits on a device.
void _surface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('portrait phone: login flow renders without overflow', (
    tester,
  ) async {
    _surface(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.init();

    await tester.pumpWidget(const EmQuestApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextFormField).at(0), 'student1');
    await tester.enterText(find.byType(TextFormField).at(1), 'quest123');
    await tester.tap(find.text('LOG IN'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('LEARN'), findsOneWidget);
  });

  testWidgets('portrait phone: dashboard stacks and scrolls to the menu', (
    tester,
  ) async {
    _surface(tester, const Size(360, 640));
    await _seed();

    await tester.pumpWidget(const MaterialApp(home: StudentDashboard()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('SIMULATION'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('My Profile'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('portrait phone: avatar studio fits above the fold', (
    tester,
  ) async {
    _surface(tester, const Size(360, 800));
    await _seed();

    await tester.pumpWidget(const MaterialApp(home: CharacterCreatorPage()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('EMQuest'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets('portrait phone: character studio profile fits', (tester) async {
    _surface(tester, const Size(360, 800));
    await _seed();

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Character Studio'), findsOneWidget);
  });

  testWidgets('simulator flips to landscape and restores portrait', (
    tester,
  ) async {
    _surface(tester, const Size(800, 360));
    await _seed();

    final orientations = <List<String>>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        orientations.add((call.arguments as List).cast<String>());
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(const MaterialApp(home: SimulatorScreen()));
    await tester.pump(const Duration(milliseconds: 50));

    expect(orientations, isNotEmpty);
    expect(orientations.last, contains('DeviceOrientation.landscapeLeft'));
    expect(orientations.last, isNot(contains('DeviceOrientation.portraitUp')));
    expect(tester.takeException(), isNull);

    // The Circuit Lab tab also renders in landscape.
    await tester.tap(find.text('Circuit Lab').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    // Leaving the simulator puts the app back in portrait.
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    expect(orientations.last, ['DeviceOrientation.portraitUp']);
  });
}
