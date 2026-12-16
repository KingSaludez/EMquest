import 'package:flutter/material.dart';

import '../../services/store.dart';

/// Full attempt history with a per-student filter and class summary.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String? _studentId; // null = all students

  String _nameOf(String id) {
    for (final a in AppStore.instance.accounts) {
      if (a.id == id) return a.displayName;
    }
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppStore.instance;
    final students = store.students;

    final entries =
        store.progress
            .where((p) => _studentId == null || p.studentId == _studentId)
            .toList()
          ..sort((a, b) => b.when.compareTo(a.when));

    return Scaffold(
      appBar: AppBar(title: const Text('Scores & Reports')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    Text('Filter:', style: theme.textTheme.titleMedium),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        key: ValueKey(_studentId),
                        initialValue: _studentId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All students'),
                          ),
                          for (final s in students)
                            DropdownMenuItem(
                              value: s.id,
                              child: Text(s.displayName),
                            ),
                        ],
                        onChanged: (v) => setState(() => _studentId = v),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? const Center(child: Text('No attempts recorded yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final e = entries[i];
                          return Card(
                            elevation: 0,
                            color: theme.colorScheme.surfaceContainerLow,
                            child: ListTile(
                              leading: Icon(switch (e.kind) {
                                'solo' => Icons.bolt,
                                'duo' => Icons.sports_mma,
                                'group' => Icons.groups,
                                _ => Icons.fitness_center,
                              }),
                              title: Text(e.activityTitle),
                              subtitle: Text(
                                '${_studentId == null ? '${_nameOf(e.studentId)} · ' : ''}'
                                '${e.kind[0].toUpperCase()}${e.kind.substring(1)}'
                                '${e.withMembers.isEmpty ? '' : ' with ${e.withMembers.join(', ')}'}'
                                ' · ${e.when.day}/${e.when.month}/${e.when.year} '
                                '${e.when.hour.toString().padLeft(2, '0')}:${e.when.minute.toString().padLeft(2, '0')}',
                              ),
                              trailing: Text(
                                '${e.score}/${e.total} (${(e.fraction * 100).round()}%)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: e.fraction >= 0.6
                                      ? Colors.green.shade700
                                      : theme.colorScheme.error,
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
    );
  }
}
