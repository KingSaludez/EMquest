import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/music_service.dart';
import 'login_screen.dart';

/// Opening screen: full-bleed EMQuest artwork with the entry button.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const _apkUrl =
      'https://github.com/KingSaludez/EMquest/raw/release-assets/EMQuest-latest.apk';

  Future<void> _openApk(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(_apkUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the download link.')),
      );
    }
  }

  void _showQr(BuildContext context) {
    final outer = context;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Get EMQuest'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/apk_download_qr.png',
              width: 220,
              height: 220,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(height: 10),
            const Text(
              'Scan with your phone camera to download the Android APK.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const SelectableText(
              _apkUrl,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10),
            ),
            const SizedBox(height: 8),
            const Text(
              'On iPhone or iPad, open this website in Safari and choose '
              'Add to Home Screen.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openApk(outer);
            },
            icon: const Icon(Icons.download),
            label: const Text('Open download'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outlined = OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.white54),
    );

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fallback gradient shown while the artwork loads (or if it fails).
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A1128),
                  Color(0xFF1B3A6B),
                  Color(0xFF16295A),
                ],
              ),
            ),
          ),
          Image.asset(
            'assets/images/emquest_bg.png',
            fit: BoxFit.cover,
            // Logo, title, and tagline are part of the artwork.
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          // Bottom scrim keeps the tagline and buttons readable over the art.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.32, 0.68, 1.0],
                colors: [
                  Colors.transparent,
                  Color(0xD9040818),
                  Color(0xF5040818),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Semantics(
                    label: 'EMQuest - Master Electricity and Magnetism',
                    child: ExcludeSemantics(
                      child: Text(
                        'Master Electricity & Magnetism',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(blurRadius: 12, color: Colors.black87),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      foregroundColor: const Color(0xFF0A1128),
                      minimumSize: const Size(280, 56),
                      textStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      shadowColor: Colors.black54,
                      elevation: 8,
                    ),
                    onPressed: () {
                      MusicService.instance.start();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bolt),
                    label: const Text('Get Started'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: OutlinedButton.icon(
                          style: outlined,
                          onPressed: () => _openApk(context),
                          icon: const Icon(Icons.android, size: 18),
                          label: const Text('Android APK'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          minimumSize: const Size(52, 40),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => _showQr(context),
                        child: const Icon(Icons.qr_code_2, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'iPhone or iPad: open this site in Safari and choose '
                    'Add to Home Screen.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
