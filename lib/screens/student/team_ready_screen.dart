import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/sound_service.dart';
import 'quiz_runner_screen.dart';

/// Pre-quiz lobby for Duo and Group sessions.
///
/// The current build simulates teammates locally: they appear online and
/// become ready shortly after the lobby opens. The countdown starts only when
/// every member is ready.
class TeamReadyScreen extends StatefulWidget {
  const TeamReadyScreen({
    super.key,
    required this.group,
    required this.assessment,
    required this.mode,
    required this.mateNames,
  });

  final Group group;
  final Assessment assessment;
  final RunnerMode mode;
  final List<String> mateNames;

  @override
  State<TeamReadyScreen> createState() => _TeamReadyScreenState();
}

class _TeamReadyScreenState extends State<TeamReadyScreen> {
  final Map<String, bool> _matesReady = {};
  final List<Timer> _mateTimers = [];
  Timer? _countdownTimer;
  bool _meReady = false;
  int? _countdown;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.mateNames.length; i++) {
      final name = widget.mateNames[i];
      _matesReady[name] = false;
      _mateTimers.add(
        Timer(Duration(milliseconds: 1200 + i * 700), () {
          if (!mounted) return;
          setState(() => _matesReady[name] = true);
          _maybeStartCountdown();
        }),
      );
    }
  }

  bool get _allReady => _meReady && _matesReady.values.every((ready) => ready);

  void _toggleMe(bool value) {
    setState(() => _meReady = value);
    if (value) {
      _maybeStartCountdown();
    } else {
      _cancelCountdown();
    }
  }

  void _maybeStartCountdown() {
    if (!_allReady || _countdownTimer != null) return;
    setState(() => _countdown = 5);
    SoundService.instance.unlock();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!_allReady) {
        timer.cancel();
        setState(() => _countdown = null);
        return;
      }
      final next = (_countdown ?? 1) - 1;
      setState(() => _countdown = next);
      if (next <= 0) {
        timer.cancel();
        SoundService.instance.complete();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) => QuizRunnerScreen(
              title: widget.assessment.title,
              questions: widget.assessment.questions,
              mode: widget.mode,
              mateNames: widget.mateNames,
            ),
          ),
        );
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (_countdown != null) setState(() => _countdown = null);
  }

  @override
  void dispose() {
    for (final timer in _mateTimers) {
      timer.cancel();
    }
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = AuthService.instance.current!;
    final total = widget.mateNames.length + 1;
    final readyCount =
        (_meReady ? 1 : 0) + _matesReady.values.where((r) => r).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Team Lobby')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                elevation: 0,
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.assessment.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.group.name} · '
                        '${widget.mode == RunnerMode.duo ? 'Duo' : 'Group'} · '
                        '$total members',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Team members', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '$readyCount / $total ready',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  children: [
                    _MemberRow(
                      name: 'You (${me.displayName})',
                      online: true,
                      ready: _meReady,
                      onChanged: _toggleMe,
                    ),
                    for (final mate in widget.mateNames)
                      _MemberRow(
                        name: mate,
                        online: true,
                        ready: _matesReady[mate] ?? false,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (_countdown != null)
                Column(
                  children: [
                    Text('Starting in', style: theme.textTheme.titleMedium),
                    Text(
                      '$_countdown',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Get ready! The quiz starts automatically.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              else
                Card(
                  elevation: 0,
                  color: theme.colorScheme.secondaryContainer.withValues(
                    alpha: 0.55,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          _meReady ? Icons.hourglass_top : Icons.touch_app,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _meReady
                                ? 'Waiting for the rest of the team to get ready.'
                                : 'Set yourself to Ready. The 5-1 countdown starts when everyone is ready.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                'Demo teammates are simulated in this build. Real online presence '
                'requires a live session backend.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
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

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.name,
    required this.online,
    required this.ready,
    this.onChanged,
  });

  final String name;
  final bool online;
  final bool ready;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
        child: Icon(Icons.person, color: theme.colorScheme.primary),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: online ? Colors.green : Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(online ? 'Online' : 'Offline'),
        ],
      ),
      trailing: onChanged != null
          ? Switch(value: ready, onChanged: onChanged)
          : Chip(
              label: Text(ready ? 'Ready' : 'Waiting'),
              visualDensity: VisualDensity.compact,
              backgroundColor: ready
                  ? Colors.green.withValues(alpha: 0.14)
                  : theme.colorScheme.surfaceContainerHighest,
            ),
    );
  }
}
