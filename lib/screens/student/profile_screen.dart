import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../models/avatar_outfit.dart';
import '../../services/auth_service.dart';
import '../../services/store.dart';
import '../../widgets/character_avatar.dart';
import '../character_creator_page.dart';

/// Student profile & character designer: big live character preview,
/// the character creator, progress points, and app settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AvatarHair _hair;
  late int _skin;
  late int _hairColor;
  late AvatarTop _top;
  late AvatarBottom _bottom;
  late AvatarShoes _shoes;
  late AvatarBackpack _backpack;
  late AvatarAccessory _accessory;
  AvatarStyle? _style;
  late int _color;
  late AvatarBackground _background;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final me = AuthService.instance.current!;
    _hair = me.avatarHair;
    _skin = me.avatarSkin;
    _hairColor = me.avatarHairColor;
    _top = me.avatarTop;
    _bottom = me.avatarBottom;
    _shoes = me.avatarShoes;
    _backpack = me.avatarBackpack;
    _accessory = me.avatarAccessory;
    _style = me.avatarStyle;
    _color = me.avatarColor;
    _background = me.avatarBackground;
  }

  Future<void> _save() async {
    final me = AuthService.instance.current!;
    final updated = me.copyWith(
      avatarStyle: _style,
      clearAvatarStyle: _style == null,
      avatarColor: _color,
      avatarAccessory: _accessory,
      avatarHair: _hair,
      avatarSkin: _skin,
      avatarHairColor: _hairColor,
      avatarTop: _top,
      avatarBottom: _bottom,
      avatarShoes: _shoes,
      avatarBackpack: _backpack,
      avatarBackground: _background,
    );
    await AppStore.instance.updateAccount(updated);
    AuthService.instance.current = updated;
    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Character saved! ⚡')));
  }

  Future<void> _openCreator() async {
    final me = AuthService.instance.current!;
    final level = me.progressPoints ~/ 100 + 1;
    final xpInLevel = me.progressPoints % 100;
    final design = await Navigator.of(context).push<CharacterDesign>(
      MaterialPageRoute(
        builder: (_) => CharacterCreatorPage(
          initialHair: _hair,
          initialSkin: _skin,
          initialHairColor: _hairColor,
          initialTop: _top,
          initialBottom: _bottom,
          initialShoes: _shoes,
          initialBackpack: _backpack,
          initialAccessory: _accessory,
          initialStyle: _style,
          initialColor: _color,
          initialBackground: _background,
          displayName: me.displayName,
          level: level,
          xp: xpInLevel,
          xpToNext: 100,
        ),
      ),
    );
    if (design == null || !mounted) return;
    setState(() {
      _hair = design.hair;
      _skin = design.skin;
      _hairColor = design.hairColor;
      _top = design.top;
      _bottom = design.bottom;
      _shoes = design.shoes;
      _backpack = design.backpack;
      _accessory = design.accessory;
      _style = design.style;
      _color = design.color;
      _background = design.background;
      _dirty = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = AuthService.instance.current!;
    final entries = AppStore.instance.progressFor(me.id);
    final totalScore = entries.fold<int>(0, (s, e) => s + e.score);
    final totalQuestions = entries.fold<int>(0, (s, e) => s + e.total);
    final average = totalQuestions == 0
        ? 0
        : (totalScore / totalQuestions * 100).round();
    final level = me.progressPoints ~/ 100 + 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Character Studio')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildHero(theme, me, level),
              const SizedBox(height: 20),
              _buildDesignerCard(theme),
              const SizedBox(height: 16),
              _buildPointsCard(theme, me, entries.length, average),
              const SizedBox(height: 16),
              _buildSettingsCard(theme),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Hero: big animated character preview -------------------------------

  Widget _buildHero(ThemeData theme, Account me, int level) {
    final accent = Color(_color);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.20),
            theme.colorScheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      child: Column(
        children: [
          // The character floats and updates live while designing.
          CharacterShowcase(
            style: _style,
            color: _color,
            accessory: _accessory,
            hair: _hair,
            skin: _skin,
            hairColor: _hairColor,
            top: _top,
            bottom: _bottom,
            shoes: _shoes,
            backpack: _backpack,
            background: _background,
            size: 190,
          ),
          const SizedBox(height: 14),
          Text(me.displayName, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '@${me.username}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.bolt, size: 16),
                label: Text('Level $level'),
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.14,
                ),
              ),
              Chip(
                avatar: const Icon(Icons.star, size: 16),
                label: Text('${me.progressPoints} points'),
                backgroundColor: theme.colorScheme.tertiary.withValues(
                  alpha: 0.14,
                ),
              ),
            ],
          ),
          if (_dirty) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(220, 50)),
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text(
                'Save Character',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---- Designer: opens the character creator -------------------------------

  Widget _buildDesignerCard(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Design Your Character',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Pick clothes, shoes, a bag, colors and fun theme gear '
              'in the creator.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(260, 52)),
                onPressed: _openCreator,
                icon: const Icon(Icons.brush),
                label: const Text(
                  'Open Character Creator',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Progress points ----------------------------------------------------

  Widget _buildPointsCard(
    ThemeData theme,
    Account me,
    int activities,
    int average,
  ) {
    Widget stat(String label, String value, IconData icon) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Progress Points', style: theme.textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                stat('Total points', '${me.progressPoints}', Icons.bolt),
                stat('Activities', '$activities', Icons.local_fire_department),
                stat('Average', '$average%', Icons.insights),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Earn points by finishing quizzes and sessions — 10 points '
              'for every correct answer. Level up every 100 points!',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Settings -----------------------------------------------------------

  Widget _buildSettingsCard(ThemeData theme) {
    final store = AppStore.instance;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Settings', style: theme.textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Appearance'),
              subtitle: const Text('Choose light or dark mode'),
              trailing: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto, size: 18),
                    label: Text('Auto'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode, size: 18),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode, size: 18),
                    label: Text('Dark'),
                  ),
                ],
                selected: {store.themeMode},
                onSelectionChanged: (s) async {
                  await store.setThemeMode(s.first);
                  setState(() {});
                },
              ),
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.volume_up_outlined),
              title: const Text('Sound effects'),
              subtitle: const Text('Quiz clicks, correct/wrong chimes'),
              value: store.soundEnabled,
              onChanged: (v) async {
                await store.setSoundEnabled(v);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}
