import 'package:flutter/material.dart';

import 'login_screen.dart';

/// Opening screen: full-bleed EMQuest artwork with the entry button.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
          // Bottom scrim keeps the tagline and button readable over the art.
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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Semantics(
                    label: 'EMQuest — Master Electricity and Magnetism',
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
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.bolt),
                    label: const Text('Get Started'),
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
