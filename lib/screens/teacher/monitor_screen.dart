import 'package:flutter/material.dart';

import '../../services/store.dart';

/// At-a-glance per-student performance for the whole class.
class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppStore.instance;
    final students = store.students;

    return Scaffold(
      appBar: AppBar(title: const Text('Monitor Student Progress')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: students.isEmpty
              ? const Center(child: Text('No students registered yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: students.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final s = students[i];
                    final entries = store.progressFor(s.id);
                    final score = entries.fold<int>(0, (a, e) => a + e.score);
                    final total = entries.fold<int>(0, (a, e) => a + e.total);
                    final avg = total == 0
                        ? 0.0
                        : (score / total * 100).round();
                    final group = store.groupForStudent(s.id);

                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              child: Text(
                                s.displayName.characters.first.toUpperCase(),
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.displayName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    entries.isEmpty
                                        ? 'No activity yet'
                                        : '${entries.length} activities · last: ${entries.first.activityTitle}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (group != null) ...[
                                    const SizedBox(height: 4),
                                    Chip(
                                      avatar: Icon(
                                        group.memberIds.length == 2
                                            ? Icons.sports_mma
                                            : Icons.groups,
                                        size: 14,
                                      ),
                                      label: Text(group.name),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 64,
                              child: Column(
                                children: [
                                  Text(
                                    '$avg%',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: avg >= 60
                                              ? Colors.green.shade700
                                              : avg > 0
                                              ? Colors.orange.shade800
                                              : theme.colorScheme.outline,
                                        ),
                                  ),
                                  Text(
                                    'average',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
