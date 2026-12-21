import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/music_service.dart';
import '../../services/quest_progress.dart';
import '../../services/sound_service.dart';
import '../../services/store.dart';
import '../../widgets/app_backdrop.dart';
import '../../widgets/character_avatar.dart';
import '../../widgets/settings_sheet.dart';
import '../welcome_screen.dart';
import 'lessons_screen.dart';
import 'mode_screen.dart';
import 'practice_screen.dart';
import 'profile_screen.dart';
import 'quest_map_screen.dart';
import 'quest_week_screen.dart';
import 'quiz_runner_screen.dart';
import 'scores_screen.dart';
import 'simulator_screen.dart';

/// Student home: a light, card-based learning hub with a navigation rail.
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => MusicService.instance.start(),
    );
  }

  Future<void> _open(Widget page) async {
    SoundService.instance.tap();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    if (mounted) setState(() {});
  }

  void _locked(String label) {
    SoundService.instance.wrong();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Complete Week 1 to unlock $label.')),
    );
  }

  void _signOut() {
    AuthService.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = AuthService.instance.current!;
    final campaign = questProgressFor(student.id);
    final weekOneMastered = campaign.isNotEmpty && campaign.first.mastered;
    final completed = campaign.where((entry) => entry.mastered).length;
    final nextIndex = campaign.indexWhere((entry) => !entry.mastered);
    final nextWeek = nextIndex == -1
        ? campaign.last.week
        : campaign[nextIndex].week;
    final allDone = nextIndex == -1;
    final level = student.progressPoints ~/ 100 + 1;
    final xp = student.progressPoints % 100;

    final activities = <_Activity>[
      _Activity(
        icon: Icons.rocket_launch,
        label: 'Quests',
        subtitle: '8-week campaign',
        colors: const [Color(0xFFEC407A), Color(0xFF8E24AA)],
        onTap: () => _open(const QuestMapScreen()),
      ),
      _Activity(
        icon: Icons.menu_book,
        label: 'Learn',
        subtitle: 'Read and learn',
        colors: const [Color(0xFF4F7DF3), Color(0xFF2457C5)],
        locked: !weekOneMastered,
        onTap: weekOneMastered
            ? () => _open(const LessonsScreen())
            : () => _locked('Learn'),
      ),
      _Activity(
        icon: Icons.quiz,
        label: 'Assessment',
        subtitle: 'Test your knowledge',
        colors: const [Color(0xFF8E63E8), Color(0xFF5E35B1)],
        locked: !weekOneMastered,
        onTap: weekOneMastered
            ? () => _openAssessmentMenu(context)
            : () => _locked('Assessment'),
      ),
      _Activity(
        icon: Icons.fitness_center,
        label: 'Practice',
        subtitle: 'Try it yourself',
        colors: const [Color(0xFF2DBE8A), Color(0xFF138A63)],
        locked: !weekOneMastered,
        onTap: weekOneMastered
            ? () => _open(const PracticeScreen())
            : () => _locked('Practice'),
      ),
      _Activity(
        icon: Icons.science,
        label: 'Simulation',
        subtitle: 'Use what you learned',
        colors: const [Color(0xFFFFB300), Color(0xFFEF6C00)],
        locked: !weekOneMastered,
        onTap: weekOneMastered
            ? () => _open(const SimulatorScreen())
            : () => _locked('Simulation'),
      ),
    ];

    final navigation = <_SidebarEntry>[
      _SidebarEntry(
        icon: Icons.home_rounded,
        label: 'Home',
        selected: true,
        onTap: () {},
      ),
      _SidebarEntry(
        icon: Icons.menu_book_rounded,
        label: 'Lessons',
        locked: !weekOneMastered,
        onTap: () => _open(const LessonsScreen()),
      ),
      _SidebarEntry(
        icon: Icons.quiz_rounded,
        label: 'Quiz',
        locked: !weekOneMastered,
        onTap: () => _openAssessmentMenu(context),
      ),
      _SidebarEntry(
        icon: Icons.fitness_center_rounded,
        label: 'Practice',
        locked: !weekOneMastered,
        onTap: () => _open(const PracticeScreen()),
      ),
      _SidebarEntry(
        icon: Icons.science_rounded,
        label: 'Simulation',
        locked: !weekOneMastered,
        onTap: () => _open(const SimulatorScreen()),
      ),
      _SidebarEntry(
        icon: Icons.person_rounded,
        label: 'Profile',
        onTap: () => _open(const ProfileScreen()),
      ),
      _SidebarEntry(
        icon: Icons.settings_rounded,
        label: 'Settings',
        onTap: () => showAppSettingsSheet(context),
      ),
      _SidebarEntry(
        icon: Icons.logout_rounded,
        label: 'Sign out',
        onTap: _signOut,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const AppBackdrop(),
              if (theme.brightness == Brightness.light)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0x66DFF3FF), Color(0x00FFFFFF)],
                    ),
                  ),
                ),
              SafeArea(
                child: Row(
                  children: [
                    if (wide)
                      SizedBox(
                        width: 224,
                        child: _Sidebar(entries: navigation, onLocked: _locked),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          wide ? 24 : 16,
                          16,
                          wide ? 28 : 16,
                          28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1080),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _header(context, student, level, xp, wide),
                                const SizedBox(height: 18),
                                _continueCard(context, nextWeek, allDone, wide),
                                const SizedBox(height: 18),
                                Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 620,
                                    ),
                                    child: _characterCard(
                                      context,
                                      student,
                                      level,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _activityGrid(context, activities),
                                const SizedBox(height: 18),
                                _lowerCards(
                                  context,
                                  completed,
                                  campaign.length,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    Account student,
    int level,
    int xp,
    bool wide,
  ) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${student.displayName}!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Level $level',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'EM Explorer',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: xp / 100,
                        minHeight: 7,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$xp / 100 XP',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          tooltip: 'Progress',
          onPressed: () => _open(const ScoresScreen()),
          icon: const Icon(Icons.notifications_none),
        ),
        const SizedBox(width: 2),
        InkWell(
          onTap: () => _open(const ProfileScreen()),
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: wide ? 58 : 50,
            height: wide ? 58 : 50,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: ClipOval(child: _avatar(student, wide ? 50 : 42)),
          ),
        ),
      ],
    );
  }

  Widget _continueCard(
    BuildContext context,
    QuestWeek week,
    bool allDone,
    bool wide,
  ) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = dark
        ? const [Color(0xFF1B2C5A), Color(0xFF233E75)]
        : const [Color(0xFFD9EEFF), Color(0xFFEDF7FF)];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          if (wide) ...[
            Container(
              width: 86,
              height: 86,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F7DF3), Color(0xFF8E63E8)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text('🚀', style: TextStyle(fontSize: 42)),
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone ? 'Campaign complete!' : 'Continue your quest!',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  allDone
                      ? 'Review your badges and replay any week.'
                      : 'Week ${week.number}: ${week.title}. Unlock new levels and badges!',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: const Color(0xFF17224B),
                    minimumSize: const Size(150, 42),
                  ),
                  onPressed: () => _open(
                    allDone
                        ? const QuestMapScreen()
                        : QuestWeekScreen(week: week),
                  ),
                  icon: Icon(allDone ? Icons.map : Icons.play_arrow),
                  label: Text(allDone ? 'View quest map' : 'Continue'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityGrid(BuildContext context, List<_Activity> activities) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 760
            ? 5
            : width >= 520
            ? 3
            : 2;
        const gap = 12.0;
        final tileWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final activity in activities)
              SizedBox(
                width: tileWidth,
                child: _ActivityTile(activity: activity),
              ),
          ],
        );
      },
    );
  }

  Widget _lowerCards(BuildContext context, int completed, int totalWeeks) {
    final theme = Theme.of(context);
    final progress = totalWeeks == 0 ? 0.0 : completed / totalWeeks;
    final progressCard = _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Progress',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final badgesCard = _InfoCard(
      child: Row(
        children: [
          Icon(Icons.emoji_events, color: Colors.amber.shade700, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Badges',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$completed / $totalWeeks earned',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 560) {
          return Row(
            children: [
              Expanded(child: progressCard),
              const SizedBox(width: 12),
              Expanded(child: badgesCard),
            ],
          );
        }
        return Column(
          children: [progressCard, const SizedBox(height: 12), badgesCard],
        );
      },
    );
  }

  Widget _characterCard(BuildContext context, Account student, int level) {
    final theme = Theme.of(context);
    return _InfoCard(
      child: Row(
        children: [
          Container(
            width: 132,
            height: 150,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primaryContainer.withValues(alpha: 0.65),
                  theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: _avatar(student, 118),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  student.username,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Level $level · ${student.progressPoints} pts',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => _open(const ProfileScreen()),
                      icon: const Icon(Icons.brush, size: 16),
                      label: const Text('Customize'),
                    ),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(Account student, double size) {
    return CharacterAvatar(
      style: student.avatarStyle,
      color: student.avatarColor,
      accessory: student.avatarAccessory,
      hair: student.avatarHair,
      skin: student.avatarSkin,
      hairColor: student.avatarHairColor,
      top: student.avatarTop,
      bottom: student.avatarBottom,
      shoes: student.avatarShoes,
      backpack: student.avatarBackpack,
      size: size,
    );
  }

  void _openAssessmentMenu(BuildContext context) {
    final student = AuthService.instance.current!;
    final group = AppStore.instance.groupForStudent(student.id);
    final teamLabel = group == null
        ? null
        : group.memberIds.length == 2
        ? 'Duo Mode'
        : group.memberIds.length >= 3
        ? 'Group Mode'
        : 'Team';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'How do you want to play?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (group != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer
                        .withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.groups),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your assigned team',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${group.name} · $teamLabel · '
                              '${group.memberIds.length} members',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _ModeTile(
                icon: Icons.bolt,
                title: 'Solo Mode',
                subtitle: 'Take any quiz on your own',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _startSolo(context);
                },
              ),
              const SizedBox(height: 10),
              _ModeTile(
                icon: Icons.sports_mma,
                title: 'Duo Mode',
                subtitle: 'Head-to-head with your partner',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(const PlayModeScreen(mode: ModeKind.duo));
                },
              ),
              const SizedBox(height: 10),
              _ModeTile(
                icon: Icons.groups,
                title: 'Group Mode',
                subtitle: 'Play together with your group',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(const PlayModeScreen(mode: ModeKind.group));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startSolo(BuildContext context) {
    final enabled = AppStore.instance.assessments
        .where((a) => a.enabled)
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AssessmentPickerScreen(
          title: 'Solo Mode',
          assessments: enabled,
          startLabel: 'Start Solo',
          onPicked: (assessment) => Navigator.push(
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
        ),
      ),
    );
  }
}

class _Activity {
  const _Activity({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.colors,
    required this.onTap,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool locked;
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final _Activity activity;

  @override
  Widget build(BuildContext context) {
    final colors = activity.locked
        ? const [Color(0xFF90A4AE), Color(0xFF546E7A)]
        : activity.colors;
    final accent = colors.last;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: activity.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          height: 132,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: activity.locked ? 0.16 : 0.32),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -10,
                child: Icon(
                  activity.icon,
                  size: 88,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: activity.locked ? 0.55 : 0.92,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            activity.locked
                                ? Icons.lock_outline
                                : activity.icon,
                            color: activity.locked ? Colors.white : accent,
                            size: 23,
                          ),
                        ),
                        const Spacer(),
                        if (activity.locked)
                          const Icon(
                            Icons.lock,
                            color: Colors.white70,
                            size: 18,
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      activity.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      activity.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 11,
                        height: 1.2,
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
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: child,
    );
  }
}

class _SidebarEntry {
  const _SidebarEntry({
    required this.icon,
    required this.label,
    required this.onTap,
    this.locked = false,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool locked;
  final bool selected;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.entries, required this.onLocked});

  final List<_SidebarEntry> entries;
  final ValueChanged<String> onLocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF16366E), Color(0xFF0E2148)],
        ),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.bolt,
                      color: Color(0xFF16366E),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'EMQuest',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              for (final entry in entries) ...[
                _SidebarItem(entry: entry, onLocked: onLocked),
                const SizedBox(height: 7),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.entry, required this.onLocked});

  final _SidebarEntry entry;
  final ValueChanged<String> onLocked;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: entry.selected ? const Color(0xFF2F7BF6) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (entry.locked) {
            onLocked(entry.label);
          } else {
            entry.onTap();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                entry.locked ? Icons.lock_outline : entry.icon,
                color: Colors.white.withValues(
                  alpha: entry.locked ? 0.55 : 0.92,
                ),
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.label,
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: entry.locked ? 0.6 : 0.92,
                    ),
                    fontSize: 15,
                    fontWeight: entry.selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              if (entry.locked)
                const Icon(Icons.lock, color: Colors.white38, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row tile used in the assessment mode chooser.
class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.14,
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
