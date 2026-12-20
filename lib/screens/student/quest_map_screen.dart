import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/quest_progress.dart';
import '../../services/sound_service.dart';
import 'quest_week_screen.dart';

/// The eight-week campaign map. Weeks unlock one at a time at 80% mastery.
class QuestMapScreen extends StatefulWidget {
  const QuestMapScreen({super.key});

  @override
  State<QuestMapScreen> createState() => _QuestMapScreenState();
}

class _QuestMapScreenState extends State<QuestMapScreen> {
  Future<void> _openWeek(QuestWeek week) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => QuestWeekScreen(week: week)),
    );
    if (mounted) setState(() {});
  }

  void _lockedMessage(QuestWeek week) {
    SoundService.instance.wrong();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Master Week ${week.number - 1} at 80% to unlock Week ${week.number}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = AuthService.instance.current;
    final progress = student == null
        ? <QuestProgress>[]
        : questProgressFor(student.id);
    final completed = progress.where((p) => p.mastered).length;
    final nextIndex = progress.indexWhere((p) => !p.mastered);

    return Scaffold(
      appBar: AppBar(title: const Text('EMQuest Campaign')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF283593), Color(0xFF6A1B9A)],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55283393),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🚀', style: TextStyle(fontSize: 46)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR 8-WEEK MISSION',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white70,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'The Electromagnetic Quest',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$completed of ${progress.length} weeks mastered. '
                      'Each week follows Learn, Explore, Simulate, then Play.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress.isEmpty
                            ? 0
                            : completed / progress.length,
                        minHeight: 9,
                        color: const Color(0xFFFFD54F),
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (nextIndex != -1)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF283593),
                        ),
                        onPressed: () => _openWeek(progress[nextIndex].week),
                        icon: Icon(
                          nextIndex == 0
                              ? Icons.play_arrow
                              : Icons.arrow_forward,
                        ),
                        label: Text(
                          nextIndex == 0
                              ? 'Start Week 1'
                              : 'Continue Week ${nextIndex + 1}',
                        ),
                      )
                    else
                      Row(
                        children: [
                          const Icon(Icons.verified, color: Color(0xFFFFD54F)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Campaign complete — all eight badges earned!',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Badge case', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in progress)
                    _BadgePill(
                      emoji: p.week.badgeEmoji,
                      label: p.week.badgeName,
                      earned: p.mastered,
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Quest map', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              for (var i = 0; i < progress.length; i++) ...[
                _WeekCard(
                  progress: progress[i],
                  index: i,
                  unlocked: questWeekUnlocked(progress, i),
                  onTap: () {
                    if (questWeekUnlocked(progress, i)) {
                      _openWeek(progress[i].week);
                    } else {
                      _lockedMessage(progress[i].week);
                    }
                  },
                ),
                if (i < progress.length - 1) const SizedBox(height: 10),
              ],
              const SizedBox(height: 16),
              Text(
                'A week is mastered at 80% or higher. Your best attempt is '
                'saved, so retrying can only improve your progress.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.emoji,
    required this.label,
    required this.earned,
  });

  final String emoji;
  final String label;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: earned
            ? Colors.amber.withValues(alpha: 0.16)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: earned
              ? Colors.amber.shade600.withValues(alpha: 0.55)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(earned ? emoji : '🔒', style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: earned
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.progress,
    required this.index,
    required this.unlocked,
    required this.onTap,
  });

  final QuestProgress progress;
  final int index;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final week = progress.week;
    final gradient = _weekGradients[index % _weekGradients.length];
    final status = progress.mastered
        ? 'Mastered · ${progress.scoreLabel}'
        : progress.attempted
        ? 'Best ${progress.scoreLabel} · keep going'
        : unlocked
        ? 'Ready to begin'
        : 'Finish Week $index to unlock';

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: progress.mastered
              ? Colors.green.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: unlocked
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: gradient,
                            )
                          : null,
                      color: unlocked
                          ? null
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      unlocked ? week.emoji : '🔒',
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WEEK ${week.number}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          week.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: unlocked
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: progress.mastered
                                ? Colors.green.shade700
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: progress.mastered
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    progress.mastered
                        ? Icons.verified
                        : unlocked
                        ? Icons.chevron_right
                        : Icons.lock_outline,
                    color: progress.mastered
                        ? Colors.green
                        : unlocked
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (unlocked) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress.attempted
                        ? progress.fraction.clamp(0.0, 1.0)
                        : 0,
                    minHeight: 6,
                    color: progress.mastered
                        ? Colors.green
                        : theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const List<List<Color>> _weekGradients = [
  [Color(0xFF5E35B1), Color(0xFF1A237E)],
  [Color(0xFF00897B), Color(0xFF004D40)],
  [Color(0xFF1E88E5), Color(0xFF0D47A1)],
  [Color(0xFF8E24AA), Color(0xFF4A148C)],
  [Color(0xFF3949AB), Color(0xFF111A4D)],
  [Color(0xFFF4511E), Color(0xFFBF360C)],
  [Color(0xFF43A047), Color(0xFF1B5E20)],
  [Color(0xFFD81B60), Color(0xFF880E4F)],
];
