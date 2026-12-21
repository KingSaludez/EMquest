import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/store.dart';
import 'quiz_runner_screen.dart';

enum ModeKind { duo, group }

/// Duo/Group entry: shows the student's teacher-assigned group and
/// lets them pick an assessment to play together.
class PlayModeScreen extends StatefulWidget {
  const PlayModeScreen({super.key, required this.mode});

  final ModeKind mode;

  @override
  State<PlayModeScreen> createState() => _PlayModeScreenState();
}

class _PlayModeScreenState extends State<PlayModeScreen> {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    await AppStore.instance.refreshFromCloud();
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = AuthService.instance.current!;
    final group = AppStore.instance.groupForStudent(student.id);
    final isDuo = widget.mode == ModeKind.duo;
    final memberCount = group?.memberIds.length ?? 0;
    final fits =
        group != null &&
        ((isDuo && memberCount == 2) || (!isDuo && memberCount >= 3));

    final assessments = AppStore.instance.assessments
        .where((a) => a.enabled && a.questions.isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isDuo ? 'Duo Mode' : 'Group Mode'),
        actions: [
          IconButton(
            tooltip: 'Refresh groups',
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: group == null
                ? _EmptyState(
                    icon: isDuo ? Icons.sports_mma : Icons.groups,
                    title: isDuo
                        ? 'No partner assigned yet'
                        : 'You are not in a group yet',
                    message: isDuo
                        ? 'Your teacher pairs students for Duo Mode. '
                              'Ask Prof. Ampere to pair you up, then tap refresh.'
                        : 'Your teacher assigns groups from the teacher '
                              'dashboard. Ask to be added, then tap refresh.',
                  )
                : !fits
                ? _MismatchState(
                    memberCount: memberCount,
                    isDuo: isDuo,
                    onSwitch: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => PlayModeScreen(
                          mode: isDuo ? ModeKind.group : ModeKind.duo,
                        ),
                      ),
                    ),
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
                                  Expanded(
                                    child: Text(
                                      group.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleLarge,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                group.memberIds
                                    .where((id) => id != student.id)
                                    .map(_memberName)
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
                                      .where((id) => id != student.id)
                                      .map(_memberName)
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

class _MismatchState extends StatelessWidget {
  const _MismatchState({
    required this.memberCount,
    required this.isDuo,
    required this.onSwitch,
  });

  final int memberCount;
  final bool isDuo;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isDuo ? Icons.groups : Icons.sports_mma,
              size: 70,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'This team has $memberCount members',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              isDuo
                  ? 'Duo Mode needs exactly 2 students. Use Group Mode for this team.'
                  : 'Group Mode needs 3 or more students. Use Duo Mode for a 2-student team.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onSwitch,
              icon: Icon(isDuo ? Icons.groups : Icons.sports_mma),
              label: Text(
                isDuo ? 'Switch to Group Mode' : 'Switch to Duo Mode',
              ),
            ),
          ],
        ),
      ),
    );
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

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
