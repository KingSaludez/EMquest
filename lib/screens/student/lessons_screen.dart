import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
                _LessonMedia(section: section),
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

class _LessonMedia extends StatelessWidget {
  const _LessonMedia({required this.section});

  final LessonSection section;

  Future<void> _openVideo(BuildContext context) async {
    final uri = Uri.tryParse(section.videoUrl ?? '');
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The video link is not valid.')),
      );
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = section.imageUrl?.trim() ?? '';
    final video = section.videoUrl?.trim() ?? '';
    if (image.isEmpty && video.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (image.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: Image.network(
                  image,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    padding: const EdgeInsets.all(20),
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Column(
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'The lesson image could not be loaded.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),
            ),
          if (image.isNotEmpty && video.isNotEmpty) const SizedBox(height: 10),
          if (video.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _openVideo(context),
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Watch the lesson video'),
            ),
        ],
      ),
    );
  }
}
