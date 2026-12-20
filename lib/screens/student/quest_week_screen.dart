import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/quest_progress.dart';
import '../../services/sound_service.dart';
import '../../services/store.dart';
import 'lessons_screen.dart';
import 'quest_stage_screen.dart';
import 'quiz_runner_screen.dart';

/// One campaign week: Learn → Explore → Simulate → Play.
class QuestWeekScreen extends StatefulWidget {
  const QuestWeekScreen({super.key, required this.week});

  final QuestWeek week;

  @override
  State<QuestWeekScreen> createState() => _QuestWeekScreenState();
}

class _QuestWeekScreenState extends State<QuestWeekScreen> {
  static const _allStages = ['learn', 'explore', 'simulate'];

  late QuestProgress _progress;
  bool _unlocked = true;
  Set<String> _completedStages = {};

  @override
  void initState() {
    super.initState();
    _refreshProgress();
  }

  void _refreshProgress() {
    final student = AuthService.instance.current;
    if (student == null) return;
    final all = questProgressFor(student.id);
    final index = all.indexWhere((p) => p.week.id == widget.week.id);
    if (index == -1) return;
    _progress = all[index];
    _unlocked = questWeekUnlocked(all, index);
    _completedStages = {
      ...AppStore.instance.questStagesFor(student.id, widget.week.id),
    };
    if (_progress.mastered) _completedStages.addAll(_allStages);
  }

  Future<void> _markStage(String stage) async {
    final student = AuthService.instance.current;
    if (student == null) return;
    await AppStore.instance.completeQuestStage(
      student.id,
      widget.week.id,
      stage,
    );
    if (!mounted) return;
    setState(_refreshProgress);
    SoundService.instance.unlock();
  }

  Lesson? get _lesson {
    for (final lesson in AppStore.instance.lessons) {
      if (lesson.id == widget.week.lessonId && lesson.enabled) return lesson;
    }
    return null;
  }

  Assessment? get _assessment {
    for (final assessment in AppStore.instance.assessments) {
      if (assessment.id == widget.week.assessmentId &&
          assessment.enabled &&
          assessment.questions.isNotEmpty) {
        return assessment;
      }
    }
    return null;
  }

  Future<void> _openLesson() async {
    final lesson = _lesson;
    if (lesson == null) {
      _showUnavailable('This lesson is not published right now.');
      return;
    }
    final lessons = AppStore.instance.lessons.where((l) => l.enabled).toList();
    final index = lessons.indexWhere((l) => l.id == lesson.id);
    if (index == -1) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonReaderScreen(lesson: lesson, lessons: lessons, index: index),
      ),
    );
    if (mounted) await _markStage('learn');
  }

  Future<void> _openStage({required bool simulation}) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            QuestStageScreen(week: widget.week, simulation: simulation),
      ),
    );
    if (completed == true && mounted) {
      await _markStage(simulation ? 'simulate' : 'explore');
    }
  }

  void _showUnavailable(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _play() async {
    final assessment = _assessment;
    if (assessment == null) {
      _showUnavailable(
        'This mission is not published right now. Ask your teacher to restore it.',
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(
          title: 'Week ${widget.week.number} · ${widget.week.title}',
          questions: assessment.questions,
          mode: RunnerMode.solo,
          mateNames: const [],
          activityId: widget.week.id,
          badgeName: widget.week.badgeName,
          masteryTarget: QuestWeek.masteryTarget,
          finalTask: widget.week.finalTask,
        ),
      ),
    );
    if (mounted) setState(_refreshProgress);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final week = widget.week;
    final gradient = _weekGradients[(week.number - 1) % _weekGradients.length];
    final assessment = _assessment;
    final lesson = _lesson;
    final maxPoints =
        (assessment?.questions.length ?? 0) + (week.finalTask?.points ?? 0);
    final passPoints = (maxPoints * QuestWeek.masteryTarget).ceil();
    final learnDone = _completedStages.contains('learn');
    final exploreDone = _completedStages.contains('explore');
    final simulateDone = _completedStages.contains('simulate');

    return Scaffold(
      appBar: AppBar(title: Text('Week ${week.number}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: gradient.last.withValues(alpha: 0.35),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(week.emoji, style: const TextStyle(fontSize: 42)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'WEEK ${week.number} OF 8',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                week.title,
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeaderChip(
                          icon: _progress.mastered
                              ? Icons.verified
                              : Icons.emoji_events_outlined,
                          label: _progress.mastered
                              ? '${week.badgeName} earned'
                              : week.badgeName,
                        ),
                        _HeaderChip(
                          icon: Icons.flag_outlined,
                          label: maxPoints > 0
                              ? '$passPoints/$maxPoints to master'
                              : '80% to master',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Your best attempt',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            _progress.scoreLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: _progress.mastered
                                  ? Colors.green.shade700
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _progress.attempted
                            ? _progress.fraction.clamp(0.0, 1.0)
                            : 0,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: _progress.mastered
                            ? Colors.green
                            : theme.colorScheme.primary,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _progress.mastered
                            ? 'Week mastered. Replay the mission any time.'
                            : 'Reach ${(QuestWeek.masteryTarget * 100).round()}% '
                                  'on the Play stage to earn the badge and unlock '
                                  'the next week.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Learning competency', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                week.competency,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 10),
              Text(
                week.objective,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              Text('Your quest path', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              if (!_unlocked)
                Card(
                  elevation: 0,
                  color: theme.colorScheme.errorContainer,
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'This week is locked. Master the previous week to open it.',
                    ),
                  ),
                )
              else ...[
                _StageTile(
                  number: 1,
                  icon: Icons.menu_book,
                  title: 'Learn',
                  subtitle: lesson == null
                      ? 'Lesson not published'
                      : '${lesson.sections.length} sections · ${lesson.title}',
                  action: learnDone ? 'Review lesson' : 'Open lesson',
                  completed: learnDone,
                  enabled: lesson != null,
                  onTap: _openLesson,
                ),
                const SizedBox(height: 10),
                _StageTile(
                  number: 2,
                  icon: Icons.explore,
                  title: 'Explore',
                  subtitle: week.exploreTitle,
                  action: exploreDone ? 'Review activity' : 'Start activity',
                  completed: exploreDone,
                  locked: !learnDone,
                  onTap: learnDone
                      ? () => _openStage(simulation: false)
                      : () =>
                            _showUnavailable('Complete the Learn stage first.'),
                ),
                const SizedBox(height: 10),
                _StageTile(
                  number: 3,
                  icon: Icons.science,
                  title: 'Simulate',
                  subtitle: week.simulateTitle,
                  action: simulateDone ? 'Replay lab' : 'Open lab',
                  completed: simulateDone,
                  locked: !exploreDone,
                  onTap: exploreDone
                      ? () => _openStage(simulation: true)
                      : () => _showUnavailable(
                          'Complete the Explore stage first.',
                        ),
                ),
                const SizedBox(height: 10),
                _StageTile(
                  number: 4,
                  icon: Icons.rocket_launch,
                  title: 'Play',
                  subtitle: assessment == null
                      ? 'Mission not published'
                      : '${assessment.questions.length} questions'
                            '${week.finalTask == null ? '' : ' + ${week.finalTask!.points}-point sentence task'}'
                            ' · $passPoints/$maxPoints to master',
                  action: _progress.mastered
                      ? 'Replay mission'
                      : 'Start mission',
                  emphasized: true,
                  completed: _progress.mastered,
                  locked: !simulateDone,
                  enabled: assessment != null,
                  onTap: simulateDone
                      ? _play
                      : () => _showUnavailable(
                          'Complete the Simulate stage first.',
                        ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  color: Colors.amber.withValues(alpha: 0.10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.emoji_events, color: Colors.amber.shade800),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Complete this week at 80% to earn the '
                            '${week.badgeName} badge and unlock '
                            '${week.number == 8 ? 'the final celebration' : 'Week ${week.number + 1}'}.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
    this.enabled = true,
    this.emphasized = false,
    this.completed = false,
    this.locked = false,
  });

  final int number;
  final IconData icon;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;
  final bool enabled;
  final bool emphasized;
  final bool completed;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = enabled && !locked
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    final stageColor = locked
        ? theme.colorScheme.onSurfaceVariant
        : completed
        ? Colors.green.shade700
        : theme.colorScheme.primary;

    return Card(
      elevation: 0,
      color: emphasized && !locked
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
          : theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: completed
              ? Colors.green.withValues(alpha: 0.45)
              : emphasized && !locked
              ? theme.colorScheme.primary.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: stageColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      locked
                          ? Icons.lock_outline
                          : completed
                          ? Icons.check
                          : icon,
                      color: stageColor,
                      size: 26,
                    ),
                    Positioned(
                      right: -8,
                      top: -8,
                      child: Container(
                        width: 18,
                        height: 18,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: stageColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$number',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$title · ${locked ? 'Locked' : action}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                locked
                    ? Icons.lock_outline
                    : completed
                    ? Icons.check_circle
                    : enabled
                    ? Icons.chevron_right
                    : Icons.lock_outline,
                color: completed
                    ? Colors.green
                    : enabled && !locked
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
