import 'package:flutter/material.dart';

import '../../data/em_content.dart';
import '../../models/models.dart';
import '../../services/store.dart';
import '../../widgets/confirm_delete.dart';
import 'lesson_editor_screen.dart';

/// Teacher can add, edit, publish/unpublish and delete lessons.
class ManageLessonsScreen extends StatefulWidget {
  const ManageLessonsScreen({super.key});

  @override
  State<ManageLessonsScreen> createState() => _ManageLessonsScreenState();
}

class _ManageLessonsScreenState extends State<ManageLessonsScreen> {
  Future<void> _openEditor([Lesson? lesson]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => LessonEditorScreen(lesson: lesson)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _deleteLesson(Lesson lesson) async {
    final confirmed = await confirmDelete(
      context,
      itemLabel: 'lesson',
      name: lesson.title,
      extraWarning: 'Students will no longer see this lesson.',
    );
    if (!confirmed || !mounted) return;
    await AppStore.instance.deleteLesson(lesson.id);
    if (mounted) setState(() {});
  }

  Future<void> _restoreBuiltIns() async {
    final existing = AppStore.instance.lessons.map((l) => l.id).toSet();
    final missing = kLessons.where((l) => !existing.contains(l.id)).toList();
    for (final lesson in missing) {
      await AppStore.instance.addLesson(lesson);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          missing.isEmpty
              ? 'All built-in lessons are already in the list.'
              : 'Restored ${missing.length} built-in '
                    '${missing.length == 1 ? 'lesson' : 'lessons'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lessons = AppStore.instance.lessons;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Lessons'),
        actions: [
          IconButton(
            tooltip: 'Restore built-in lessons',
            icon: const Icon(Icons.restore),
            onPressed: _restoreBuiltIns,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add),
        label: const Text('New lesson'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: lessons.isEmpty
              ? _EmptyLessons(onCreate: _openEditor)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  itemCount: lessons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final lesson = lessons[i];
                    return _LessonCard(
                      lesson: lesson,
                      onOpen: () => _openEditor(lesson),
                      onToggle: (v) async {
                        await AppStore.instance.setLessonEnabled(lesson.id, v);
                        setState(() {});
                      },
                      onDelete: () => _deleteLesson(lesson),
                    );
                  },
                ),
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
  });

  final Lesson lesson;
  final VoidCallback onOpen;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(lesson.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${lesson.sections.length} section'
                          '${lesson.sections.length == 1 ? '' : 's'}'
                          ' · ${lesson.isCustom ? 'custom' : 'built-in'}'
                          ' · ${lesson.enabled ? 'published' : 'hidden'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(value: lesson.enabled, onChanged: onToggle),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLessons extends StatelessWidget {
  const _EmptyLessons({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'No lessons yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Create a lesson, or restore the built-in EMQuest lessons '
              'from the restore button above.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create a lesson'),
            ),
          ],
        ),
      ),
    );
  }
}
