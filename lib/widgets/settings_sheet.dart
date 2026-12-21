import 'package:flutter/material.dart';

import '../services/music_service.dart';
import '../services/store.dart';

/// Shows the quick-settings sheet (appearance + sound) as a bottom sheet.
Future<void> showAppSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const AppSettingsSheet(),
  );
}

/// Compact settings: light/dark/auto appearance and the sound toggle.
class AppSettingsSheet extends StatefulWidget {
  const AppSettingsSheet({super.key});

  @override
  State<AppSettingsSheet> createState() => _AppSettingsSheetState();
}

class _AppSettingsSheetState extends State<AppSettingsSheet> {
  late double _musicVolume = AppStore.instance.musicVolume;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppStore.instance;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.settings, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Settings',
                  style: theme.textTheme.titleLarge?.copyWith(height: 1.2),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Appearance', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentedButton<ThemeMode>(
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
            const SizedBox(height: 8),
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
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.music_note_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Background music',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${_musicVolume.round()}%',
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
            Slider(
              value: _musicVolume,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${_musicVolume.round()}%',
              onChanged: (value) {
                setState(() => _musicVolume = value);
                MusicService.instance.setVolume(value);
              },
              onChangeEnd: (value) async {
                await store.setMusicVolume(value);
                await MusicService.instance.start();
                await MusicService.instance.setVolume(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
