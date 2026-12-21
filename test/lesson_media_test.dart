import 'package:educ_app/models/models.dart';
import 'package:educ_app/screens/student/lessons_screen.dart';
import 'package:educ_app/services/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('lesson media fields round-trip through the saved map', () {
    const section = LessonSection(
      heading: 'Watch',
      body: 'A short explanation.',
      imageUrl: 'https://example.com/diagram.png',
      videoUrl: 'https://example.com/video',
    );

    final restored = LessonSection.fromMap(section.toMap());
    expect(restored.imageUrl, 'https://example.com/diagram.png');
    expect(restored.videoUrl, 'https://example.com/video');
  });

  testWidgets('lesson reader shows the teacher video action', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.init();

    const lesson = Lesson(
      id: 'lesson-media-test',
      title: 'Media lesson',
      emoji: '🎬',
      assessmentId: null,
      sections: [
        LessonSection(
          heading: 'Watch this',
          body: 'Use the video to see the idea in action.',
          videoUrl: 'https://example.com/video',
        ),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: LessonReaderScreen(lesson: lesson, lessons: [lesson], index: 0),
      ),
    );
    await tester.pump();

    expect(find.text('Watch the lesson video'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
