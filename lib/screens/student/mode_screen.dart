import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/store.dart';
import 'quiz_runner_screen.dart';

enum ModeKind { duo, group }

/// Duo/Group entry: shows the student's teacher-assigned group and
/// lets them pick an assessment to play together.
class PlayModeScreen extends StatelessWidget {
  const PlayModeScreen({super.key, required this.mode});

  final ModeKind mode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = AuthService.instance.current!;
    final group = AppStore.instance.groupForStudent(student.id);

    final isDuo = mode == ModeKind.duo;
    final fits =
        group != null &&
        ((isDuo && group.memberIds.length == 2) ||
            (!isDuo && group.memberIds.length >= 3));

    final assessments = AppStore.instance.assessments
        .where((a) => a.enabled)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(isDuo ? 'Duo Mode' : 'Group Mode')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: !fits
                ? _EmptyState(
                    icon: isDuo ? Icons.sports_mma : Icons.groups,
                    title: isDuo
                        ? 'No partner assigned yet'
                        : 'You are not in a group yet',
                    message: isDuo
                        ? 'Your teacher pairs students for Duo Mode. '
                              'Ask Prof. Ampere to pair you up!'
                        : 'Your teacher assigns groups from the teacher '
                              'dashboard. Ask to be added, then come back!',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        elevation: 0,
                        color: theme.colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(isDuo ? Icons.sports_mma : Icons.groups),
                                  const SizedBox(width: 8),
                                  Text(
                                    group.name,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                group.memberIds
                                    .map(_memberName)
                                    .where((n) => n != student.displayName)
                                    .join(', '),
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'How it works: everyone answers together. '
                                'The first answer submitted is your group’s '
                                'official answer, and every teammate sees it '
                                'live in the answer feed.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Choose an assessment to play',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: assessments.isEmpty
                            ? const Center(
                                child: Text('No assessments available yet.'),
                              )
                            : ListView.separated(
                                itemCount: assessments.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, i) {
                                  final a = assessments[i];
                                  final mates = group.memberIds
                                      .map(_memberName)
                                      .where((n) => n != student.displayName)
                                      .toList();
                                  return Card(
                                    elevation: 0,
                                    color:
                                        theme.colorScheme.surfaceContainerLow,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(
                                        color: theme.colorScheme.outlineVariant,
                                      ),
                                    ),
                                    child: ListTile(
                                      title: Text(a.title),
                                      subtitle: Text(
                                        '${a.questions.length} questions',
                                      ),
                                      trailing: FilledButton.tonal(
                                        onPressed: () =>
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    QuizRunnerScreen(
                                                      title: a.title,
                                                      questions: a.questions,
                                                      mode: isDuo
                                                          ? RunnerMode.duo
                                                          : RunnerMode.group,
                                                      mateNames: mates,
                                                    ),
                                              ),
                                            ),
                                        child: Text(
                                          isDuo
                                              ? 'Start duel'
                                              : 'Start session',
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  String _memberName(String id) {
    for (final a in AppStore.instance.accounts) {
      if (a.id == id) return a.displayName;
    }
    return 'Unknown';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 72, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
