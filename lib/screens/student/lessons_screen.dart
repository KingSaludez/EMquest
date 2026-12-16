import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/store.dart';
import 'quiz_runner_screen.dart';

/// Reading list of teacher-enabled lessons with a detail view.
class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lessons = AppStore.instance.lessons.where((l) => l.enabled).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: lessons.isEmpty
              ? const Center(child: Text('No lessons published yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: lessons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final lesson = lessons[i];
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Text(
                          lesson.emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                        title: Text(
                          lesson.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${lesson.sections.length} section${lesson.sections.length == 1 ? '' : 's'}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => LessonReaderScreen(
                              lesson: lesson,
                              lessons: lessons,
                              index: i,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Reader for one lesson, with previous/next navigation and a
/// button to take the lesson's quiz.
class LessonReaderScreen extends StatelessWidget {
  const LessonReaderScreen({
    super.key,
    required this.lesson,
    required this.lessons,
    required this.index,
  });

  final Lesson lesson;
  final List<Lesson> lessons;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assessment = lesson.assessmentId == null
        ? null
        : AppStore.instance.assessments
              .where(
                (a) =>
                    a.id == lesson.assessmentId &&
                    a.enabled &&
                    a.questions.isNotEmpty,
              )
              .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Text(lesson.emoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lesson.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final section in lesson.sections) ...[
                Text(section.heading, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  section.body,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 24),
              ],
              if (assessment != null) ...[
                const Divider(height: 32),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => QuizRunnerScreen(
                        title: assessment.title,
                        questions: assessment.questions,
                        mode: RunnerMode.solo,
                        mateNames: const [],
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.quiz),
                  label: Text('Take the ${assessment.title}'),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (index > 0)
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => LessonReaderScreen(
                            lesson: lessons[index - 1],
                            lessons: lessons,
                            index: index - 1,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(lessons[index - 1].title),
                    )
                  else
                    const SizedBox.shrink(),
                  if (index < lessons.length - 1)
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => LessonReaderScreen(
                            lesson: lessons[index + 1],
                            lessons: lessons,
                            index: index + 1,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(lessons[index + 1].title),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
