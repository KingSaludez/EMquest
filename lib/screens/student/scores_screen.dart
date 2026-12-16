import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/store.dart';

/// A student's score history, averages, and a bar chart of recent runs.
class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = AuthService.instance.current!;
    final entries = AppStore.instance.progressFor(student.id);

    final totalScore = entries.fold<int>(0, (s, e) => s + e.score);
    final totalQuestions = entries.fold<int>(0, (s, e) => s + e.total);
    final average = totalQuestions == 0
        ? 0.0
        : (totalScore / totalQuestions * 100).round();
    final recent = entries.take(8).toList().reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Scores & Progress')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    'No activity yet — play a quiz or join a session\n'
                    'and your scores will show up here.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      children: [
                        _StatCard(
                          label: 'Activities',
                          value: '${entries.length}',
                          icon: Icons.local_fire_department,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: 'Questions answered',
                          value: '$totalQuestions',
                          icon: Icons.fact_check_outlined,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: 'Average',
                          value: '$average%',
                          icon: Icons.insights,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Recent runs', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (recent.length >= 2) ...[
                      Card(
                        elevation: 0,
                        color: theme.colorScheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            height: 160,
                            child: CustomPaint(
                              painter: _BarChartPainter(recent),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      child: Column(
                        children: [
                          for (final e in entries)
                            ListTile(
                              leading: Icon(_kindIcon(e.kind)),
                              title: Text(e.activityTitle),
                              subtitle: Text(
                                '${_kindLabel(e.kind)}'
                                '${e.withMembers.isEmpty ? '' : ' with ${e.withMembers.join(', ')}'}'
                                ' · ${_dateLabel(e.when)}',
                              ),
                              trailing: Text(
                                '${e.score}/${e.total}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: e.fraction >= 0.6
                                      ? Colors.green.shade700
                                      : theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  static IconData _kindIcon(String kind) => switch (kind) {
    'solo' => Icons.bolt,
    'duo' => Icons.sports_mma,
    'group' => Icons.groups,
    _ => Icons.fitness_center,
  };

  static String _kindLabel(String kind) => switch (kind) {
    'solo' => 'Solo',
    'duo' => 'Duo',
    'group' => 'Group',
    _ => 'Practice',
  };

  static String _dateLabel(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    return '${t.day}/${t.month}/${t.year}';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter(this.entries);

  final List<ProgressEntry> entries;

  @override
  void paint(Canvas canvas, Size size) {
    final n = entries.length;
    if (n == 0) return;

    const minBarWidth = 18.0;
    final gap = size.width / (n * 2 + 1);
    final barWidth = ((size.width - gap * (n + 1)) / n).clamp(
      minBarWidth,
      48.0,
    );

    // Baseline.
    final axis = Paint()
      ..color = const Color(0xFFB0B0B0)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      axis,
    );

    for (var i = 0; i < n; i++) {
      final e = entries[i];
      final barHeight = size.height * e.fraction.clamp(0.0, 1.0);
      final left = gap + i * (barWidth + gap);

      final color = switch (e.kind) {
        'solo' => const Color(0xFF3949AB),
        'duo' => const Color(0xFFFF8F00),
        'group' => const Color(0xFF00897B),
        _ => const Color(0xFF8E5AA8),
      };

      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, size.height - barHeight, barWidth, barHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(rrect, Paint()..color = color);

      // Percentage label above the bar.
      final tp = TextPainter(
        text: TextSpan(
          text: '${(e.fraction * 100).round()}%',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          left + (barWidth - tp.width) / 2,
          size.height - barHeight - tp.height - 4,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter old) => old.entries != entries;
}
