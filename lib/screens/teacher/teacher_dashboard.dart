import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/music_service.dart';
import '../../services/store.dart';
import '../../widgets/app_backdrop.dart';
import '../../widgets/settings_sheet.dart';
import '../welcome_screen.dart';
import 'assessment_builder_screen.dart';
import 'groups_screen.dart';
import 'manage_assessments_screen.dart';
import 'manage_challenges_screen.dart';
import 'manage_lessons_screen.dart';
import 'manage_students_screen.dart';
import 'monitor_screen.dart';
import 'reports_screen.dart';

/// Home for teachers: a cosmic command center with live class stats,
/// content shortcuts and a snapshot of recent student activity.
class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => MusicService.instance.start(),
    );
  }

  /// Opens a management screen and refreshes the stats when it pops.
  Future<void> _open(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    if (mounted) setState(() {});
  }

  Future<void> _newAssessment(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AssessmentBuilderScreen()),
    );
    if (mounted) setState(() {});
  }

  void _signOut(BuildContext context) {
    AuthService.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final teacher = AuthService.instance.current!;
    final students = store.students;
    final attempts = [...store.progress]
      ..sort((a, b) => b.when.compareTo(a.when));

    final average = _classAverage(store);
    final top = _topStudent(store);
    final names = {for (final a in store.accounts) a.id: a.displayName};

    final liveLessons = store.lessons.where((l) => l.enabled).length;
    final liveAssessments = store.assessments.where((a) => a.enabled).length;
    final liveChallenges = store.challenges.where((c) => c.enabled).length;

    final tools = <_Tool>[
      _Tool(
        icon: Icons.people_alt_rounded,
        title: 'Manage students',
        subtitle: 'Create, edit, or remove student accounts',
        badge: '${students.length} students',
        colors: const [Color(0xFF5C6BC0), Color(0xFF283593)],
        page: const ManageStudentsScreen(),
      ),
      _Tool(
        icon: Icons.menu_book_rounded,
        title: 'Manage lessons',
        subtitle: 'Create, enable, or remove EM lessons',
        badge: '$liveLessons/${store.lessons.length} live',
        colors: const [Color(0xFF7E57C2), Color(0xFF4527A0)],
        page: const ManageLessonsScreen(),
      ),
      _Tool(
        icon: Icons.quiz_rounded,
        title: 'Manage assessments',
        subtitle: 'Build quizzes and choose what students see',
        badge: '$liveAssessments/${store.assessments.length} live',
        colors: const [Color(0xFF42A5F5), Color(0xFF1565C0)],
        page: const ManageAssessmentsScreen(),
      ),
      _Tool(
        icon: Icons.fitness_center_rounded,
        title: 'Practice & challenges',
        subtitle: 'Short drills with star difficulty',
        badge: '$liveChallenges/${store.challenges.length} live',
        colors: const [Color(0xFFFFB300), Color(0xFFEF6C00)],
        page: const ManageChallengesScreen(),
      ),
      _Tool(
        icon: Icons.groups_rounded,
        title: 'Manage groups',
        subtitle: 'Pair students into duo and group teams',
        badge: '${store.groups.length} teams',
        colors: const [Color(0xFF26A69A), Color(0xFF00695C)],
        page: const GroupsScreen(),
      ),
      _Tool(
        icon: Icons.show_chart_rounded,
        title: 'Monitor progress',
        subtitle: 'See averages and activity at a glance',
        badge: '${students.length} students',
        colors: const [Color(0xFFEC407A), Color(0xFFAD1457)],
        page: const MonitorScreen(),
      ),
      _Tool(
        icon: Icons.receipt_long_rounded,
        title: 'View scores & reports',
        subtitle: 'Full attempt history for every student',
        badge: '${attempts.length} attempts',
        colors: const [Color(0xFF66BB6A), Color(0xFF2E7D32)],
        page: const ReportsScreen(),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        final sideBySide = constraints.maxWidth >= 980;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const AppBackdrop(),
              SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    narrow ? 16 : 28,
                    12,
                    narrow ? 16 : 28,
                    32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _topBar(context, teacher, narrow),
                          SizedBox(height: narrow ? 20 : 28),
                          _hero(narrow),
                          SizedBox(height: narrow ? 18 : 22),
                          _statGrid(
                            students: students,
                            groups: store.groups,
                            attempts: attempts.length,
                            average: average,
                            narrow: narrow,
                          ),
                          if (store.groups.isEmpty) ...[
                            const SizedBox(height: 14),
                            _setupHint(context, narrow),
                          ],
                          SizedBox(height: narrow ? 24 : 28),
                          if (sideBySide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _workspace(
                                    context,
                                    tools,
                                    narrow: false,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 2,
                                  child: _snapshot(
                                    context,
                                    average: average,
                                    top: top,
                                    attempts: attempts,
                                    names: names,
                                    studentCount: students.length,
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            _workspace(context, tools, narrow: narrow),
                            const SizedBox(height: 20),
                            _snapshot(
                              context,
                              average: average,
                              top: top,
                              attempts: attempts,
                              names: names,
                              studentCount: students.length,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---- Top bar -------------------------------------------------------------

  ButtonStyle _topButtonStyle() => IconButton.styleFrom(
    foregroundColor: Colors.white,
    backgroundColor: const Color(0xFF141B4D),
    side: const BorderSide(color: Colors.white, width: 2),
    shadowColor: Colors.black45,
    elevation: 6,
  );

  Widget _topBar(BuildContext context, Account teacher, bool narrow) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _IdentityPill(teacher: teacher, compact: narrow),
          ),
        ),
        _settingsButton(context, narrow),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Sign out',
          onPressed: () => _signOut(context),
          style: _topButtonStyle(),
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }

  Widget _settingsButton(BuildContext context, bool narrow) {
    if (narrow) {
      return IconButton(
        tooltip: 'Settings',
        onPressed: () => showAppSettingsSheet(context),
        style: _topButtonStyle(),
        icon: const Icon(Icons.settings),
      );
    }
    return Tooltip(
      message: 'Settings',
      child: InkWell(
        onTap: () => showAppSettingsSheet(context),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF24408E), Color(0xFF1A237E)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black45)],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Hero ----------------------------------------------------------------

  Widget _hero(bool narrow) {
    final newAssessment = _heroAction(
      context,
      icon: Icons.add_rounded,
      label: 'New assessment',
      colors: const [Color(0xFF5C6BC0), Color(0xFF283593)],
      onTap: () => _newAssessment(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Teacher Dashboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: narrow ? 27 : 36,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      shadows: const [
                        Shadow(blurRadius: 18, color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Here's how your class is doing today.",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: narrow ? 12.5 : 14.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (!narrow) ...[const SizedBox(width: 20), _TodayChip()],
          ],
        ),
        const SizedBox(height: 16),
        if (narrow)
          SizedBox(width: double.infinity, child: newAssessment)
        else
          newAssessment,
      ],
    );
  }

  Widget _heroAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required List<Color> colors,
  }) {
    final radius = BorderRadius.circular(26);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.75),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.last.withValues(alpha: 0.45),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 19),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Stats ---------------------------------------------------------------

  Widget _statGrid({
    required List<Account> students,
    required List<Group> groups,
    required int attempts,
    required int average,
    required bool narrow,
  }) {
    final stats = <_Stat>[
      _Stat(
        icon: Icons.school_rounded,
        label: 'Students',
        value: '${students.length}',
        accent: const Color(0xFF42A5F5),
      ),
      _Stat(
        icon: Icons.groups_rounded,
        label: 'Teams',
        value: '${groups.length}',
        accent: const Color(0xFF26A69A),
      ),
      _Stat(
        icon: Icons.insights_rounded,
        label: 'Average',
        value: attempts == 0 ? '—' : '$average%',
        accent: const Color(0xFFFFB300),
      ),
      _Stat(
        icon: Icons.fact_check_rounded,
        label: 'Attempts',
        value: '$attempts',
        accent: const Color(0xFFEC407A),
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        const gap = 12.0;
        final perRow = narrow ? 2 : 4;
        final width = (c.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final stat in stats)
              SizedBox(
                width: width,
                height: 88,
                child: _StatCard(stat: stat),
              ),
          ],
        );
      },
    );
  }

  Widget _setupHint(BuildContext context, bool narrow) {
    const teal = Color(0xFF26A69A);
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, narrow ? 8 : 10, 10),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: teal.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF80CBC4),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Duo & Group modes unlock once you put students into teams.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 12.5,
                height: 1.3,
              ),
            ),
          ),
          TextButton(
            onPressed: () => _open(context, const GroupsScreen()),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF80CBC4),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Set up',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Workspace -----------------------------------------------------------

  Widget _workspace(
    BuildContext context,
    List<_Tool> tools, {
    required bool narrow,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Class Workspace',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            if (!narrow)
              Text(
                'Tap a card to manage',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.38),
                  fontSize: 12,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            const gap = 14.0;
            final columns = c.maxWidth < 520 ? 1 : 2;
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final tool in tools)
                  SizedBox(
                    width: width,
                    height: 142,
                    child: _ToolCard(
                      tool: tool,
                      onTap: () => _open(context, tool.page),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ---- Class snapshot ------------------------------------------------------

  Widget _snapshot(
    BuildContext context, {
    required int average,
    required (String, int)? top,
    required List<ProgressEntry> attempts,
    required Map<String, String> names,
    required int studentCount,
  }) {
    final recent = attempts.take(4).toList();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                color: Color(0xFFFFC107),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Class Snapshot',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _open(context, const MonitorScreen()),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Monitor',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white.withValues(alpha: 0.54),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _AverageRing(percent: attempts.isEmpty ? 0 : average, size: 90),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Class average',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.54),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      attempts.isEmpty
                          ? 'No attempts yet'
                          : '$studentCount learners · ${attempts.length} attempts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 15,
                          color: Color(0xFFFFC107),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            top == null
                                ? 'Top learner — none yet'
                                : 'Top learner: ${top.$1} (${top.$2}%)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'RECENT ACTIVITY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${attempts.length} total',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.38),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No student attempts yet.\nPublish an assessment and scores will show up here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.38),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            )
          else
            for (final entry in recent)
              _ActivityRow(
                entry: entry,
                name: names[entry.studentId] ?? 'Student',
              ),
        ],
      ),
    );
  }
}

// ---- Small shared pieces ---------------------------------------------------

class _IdentityPill extends StatelessWidget {
  const _IdentityPill({required this.teacher, required this.compact});

  final Account teacher;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(5, 5, compact ? 12 : 16, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF141B4D), Color(0xFF0A1128)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black45)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: Container(
              width: 36,
              height: 36,
              color: Colors.white,
              child: Image.asset(
                'assets/images/emquest_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.science_rounded,
                  color: Color(0xFF141B4D),
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'TEACHER',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.54),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            size: 15,
            color: Colors.white70,
          ),
          const SizedBox(width: 8),
          Text(
            _todayLabel(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: stat.accent.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: stat.accent.withValues(alpha: 0.35)),
            ),
            child: Icon(stat.icon, color: stat.accent, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.value,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                Text(
                  stat.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.54),
                    fontSize: 11.5,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tool {
  const _Tool({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.colors,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final List<Color> colors;
  final Widget page;
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool, required this.onTap});

  final _Tool tool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = tool.colors.last;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tool.colors,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Soft gloss across the top-left corner.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.center,
                          colors: [
                            Colors.white.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Oversized icon watermark.
                Positioned(
                  right: -14,
                  bottom: -22,
                  child: Icon(
                    tool.icon,
                    size: 118,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(tool.icon, color: accent, size: 21),
                          ),
                          const Spacer(),
                          _Badge(text: tool.badge),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 20,
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        tool.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tool.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AverageRing extends StatelessWidget {
  const _AverageRing({required this.percent, required this.size});

  final int percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(percent: percent),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              Text(
                'avg',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.54),
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.percent});

  final int percent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = Colors.white.withValues(alpha: 0.10),
    );

    if (percent <= 0) return;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 3 / 2,
        colors: [Color(0xFF42A5F5), Color(0xFF7E57C2), Color(0xFFEC407A)],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * (percent / 100),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.percent != percent;
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry, required this.name});

  final ProgressEntry entry;
  final String name;

  @override
  Widget build(BuildContext context) {
    final percent = (entry.fraction * 100).round();
    final color = percent >= 80
        ? const Color(0xFF69F0AE)
        : percent >= 50
        ? const Color(0xFFFFD54F)
        : const Color(0xFFFF8A80);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          _InitialBadge(name: name),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${entry.activityTitle} · ${_relativeTime(entry.when)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.38),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.40)),
            ),
            child: Text(
              '${entry.score}/${entry.total}',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InitialBadge extends StatelessWidget {
  const _InitialBadge({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    const palette = [
      Color(0xFF7E57C2),
      Color(0xFF42A5F5),
      Color(0xFF26A69A),
      Color(0xFFEC407A),
      Color(0xFFFB8C00),
    ];
    final accent = palette[name.hashCode.abs() % palette.length];
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();

    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent, Color.lerp(accent, Colors.black, 0.30)!],
        ),
      ),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ---- Data helpers ----------------------------------------------------------

int _classAverage(AppStore store) {
  var score = 0;
  var total = 0;
  for (final entry in store.progress) {
    score += entry.score;
    total += entry.total;
  }
  return total == 0 ? 0 : (score / total * 100).round();
}

(String, int)? _topStudent(AppStore store) {
  (String, int)? best;
  for (final student in store.students) {
    final entries = store.progressFor(student.id);
    if (entries.isEmpty) continue;
    var score = 0;
    var total = 0;
    for (final entry in entries) {
      score += entry.score;
      total += entry.total;
    }
    if (total == 0) continue;
    final percent = (score / total * 100).round();
    if (best == null || percent > best.$2) {
      best = (student.displayName, percent);
    }
  }
  return best;
}

String _relativeTime(DateTime when) {
  final diff = DateTime.now().difference(when);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${when.day}/${when.month}';
}

String _todayLabel() {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final now = DateTime.now();
  return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
}
