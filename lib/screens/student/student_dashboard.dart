import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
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
import 'quiz_runner_screen.dart';
import 'simulator_screen.dart';

/// Home for students: the cosmic hub with the core menu.
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  @override
  Widget build(BuildContext context) {
    final student = AuthService.instance.current!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final showcaseLabel = dark ? Colors.white : theme.colorScheme.onSurface;
    final showcaseSubtitle = dark
        ? Colors.white70
        : theme.colorScheme.onSurfaceVariant;
    final campaign = questProgressFor(student.id);
    final weekOneMastered = campaign.isNotEmpty && campaign.first.mastered;

    final activities = <(IconData, String, Gradient, VoidCallback, bool)>[
      (
        Icons.rocket_launch,
        'Quests',
        const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFEC407A), Color(0xFF8E24AA)],
        ),
        () async {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const QuestMapScreen()),
          );
          if (mounted) setState(() {});
        },
        false,
      ),
      (
        Icons.menu_book,
        'Learn',
        const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF7E57C2), Color(0xFF4527A0)],
        ),
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const LessonsScreen()),
        ),
        !weekOneMastered,
      ),
      (
        Icons.quiz,
        'Assessment',
        const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
        ),
        () => _openAssessmentMenu(context),
        !weekOneMastered,
      ),
      (
        Icons.fitness_center,
        'Practice',
        const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFFB300), Color(0xFFEF6C00)],
        ),
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const PracticeScreen()),
        ),
        !weekOneMastered,
      ),
      (
        Icons.science,
        'Simulation',
        const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF26A69A), Color(0xFF00695C)],
        ),
        () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SimulatorScreen()),
        ),
        !weekOneMastered,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const AppBackdrop(),
              SafeArea(
                child: Column(
                  children: [
                    // Top bar: greeting on the left, profile & sign out on the right.
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 10 : 24,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          // Username pill (upper left).
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFF141B4D), Color(0xFF0A1128)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 12,
                                  color: Colors.black45,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person,
                                    color: Color(0xFF141B4D),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    student.username,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // Settings pill (top right) — opens quick settings.
                          Tooltip(
                            message: 'Settings',
                            child: InkWell(
                              onTap: () => showAppSettingsSheet(context),
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: narrow ? 10 : 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF24408E),
                                      Color(0xFF1A237E),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 12,
                                      color: Colors.black45,
                                    ),
                                  ],
                                ),
                                child: narrow
                                    ? const Icon(
                                        Icons.settings,
                                        color: Colors.white,
                                        size: 22,
                                      )
                                    : const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.settings,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Settings',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Sign out',
                            onPressed: () {
                              AuthService.instance.signOut();
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute<void>(
                                  builder: (_) => const WelcomeScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            style: IconButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.black38,
                            ),
                            icon: const Icon(Icons.logout),
                          ),
                        ],
                      ),
                    ),
                    // Character in the middle + pill menu on the right, or the
                    // stacked arrangement when the window is narrow (phones).
                    Expanded(
                      child: narrow
                          ? _portraitMenu(context, student, activities)
                          : Stack(
                              children: [
                                // The created character, shown in the middle.
                                Align(
                                  alignment: const Alignment(-0.42, -0.05),
                                  child: CharacterShowcase(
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
                                    background: student.avatarBackground,
                                    size: 240,
                                    label: student.displayName,
                                    subtitle:
                                        'Level ${student.progressPoints ~/ 100 + 1}'
                                        ' • ${student.progressPoints} pts',
                                    labelColor: showcaseLabel,
                                    subtitleColor: showcaseSubtitle,
                                  ),
                                ),
                                // Pill menu: vertically centered, nudged right of center.
                                Align(
                                  alignment: const Alignment(0.55, 0),
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                      horizontal: 32,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 440,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (final (
                                                icon,
                                                label,
                                                gradient,
                                                onTap,
                                                locked,
                                              )
                                              in activities) ...[
                                            _MenuPill(
                                              icon: icon,
                                              label: label,
                                              gradient: gradient,
                                              onTap: onTap,
                                              locked: locked,
                                            ),
                                            const SizedBox(height: 18),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              // My Profile pill (lower right). In portrait it sits at the end of
              // the scrolling menu instead, so it never covers the pills.
              if (!narrow)
                Positioned(right: 32, bottom: 28, child: _profilePill(context)),
            ],
          ),
        );
      },
    );
  }

  /// Stacked layout used in portrait: character first, then the menu
  /// pills and the profile shortcut, all in one vertical scroll.
  Widget _portraitMenu(
    BuildContext context,
    Account student,
    List<(IconData, String, Gradient, VoidCallback, bool)> activities,
  ) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        children: [
          CharacterShowcase(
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
            background: student.avatarBackground,
            size: 200,
            label: student.displayName,
            subtitle:
                'Level ${student.progressPoints ~/ 100 + 1}'
                ' • ${student.progressPoints} pts',
            labelColor: dark ? Colors.white : theme.colorScheme.onSurface,
            subtitleColor: dark
                ? Colors.white70
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                for (final (icon, label, gradient, onTap, locked)
                    in activities) ...[
                  _MenuPill(
                    icon: icon,
                    label: label,
                    gradient: gradient,
                    onTap: onTap,
                    locked: locked,
                  ),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 4),
                _profilePill(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilePill(BuildContext context) => Tooltip(
    message: 'My Profile',
    child: InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
      ),
      borderRadius: BorderRadius.circular(26),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF3F51B5), Color(0xFF1A237E)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(blurRadius: 14, color: Colors.black54)],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              'My Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 6),
            Icon(Icons.chevron_right, color: Colors.white, size: 24),
          ],
        ),
      ),
    ),
  );

  /// Lets the student pick how to play, then routes to the right screen.
  void _openAssessmentMenu(BuildContext context) {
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
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const PlayModeScreen(mode: ModeKind.duo),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _ModeTile(
                icon: Icons.groups,
                title: 'Group Mode',
                subtitle: 'Play together with your group',
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const PlayModeScreen(mode: ModeKind.group),
                    ),
                  );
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

/// Glossy pill button: icon badge, label, chevron — like the mock menu.
class _MenuPill extends StatelessWidget {
  const _MenuPill({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = locked
        ? const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF90A4AE), Color(0xFF546E7A)],
          )
        : gradient;
    final accent = switch (effectiveGradient) {
      LinearGradient g => g.colors.last,
      _ => Colors.deepPurple,
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (locked) {
            SoundService.instance.wrong();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Complete Week 1 to unlock $label.')),
            );
          } else {
            SoundService.instance.tap();
            onTap();
          }
        },
        borderRadius: BorderRadius.circular(34),
        child: Ink(
          height: 62,
          decoration: BoxDecoration(
            gradient: effectiveGradient,
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: locked ? 0.18 : 0.5),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: locked ? 0.55 : 0.95),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  locked ? Icons.lock_outline : icon,
                  color: locked ? Colors.white : accent,
                  size: 26,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: locked ? 0.8 : 1),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    shadows: const [
                      Shadow(blurRadius: 6, color: Colors.black38),
                    ],
                  ),
                ),
              ),
              Icon(
                locked ? Icons.lock_outline : Icons.chevron_right,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}
