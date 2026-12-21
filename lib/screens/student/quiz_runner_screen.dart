import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/sound_service.dart';
import '../../services/store.dart';

/// Lets a student choose an assessment, then starts it.
class AssessmentPickerScreen extends StatelessWidget {
  const AssessmentPickerScreen({
    super.key,
    required this.title,
    required this.assessments,
    required this.onPicked,
    this.startLabel,
  });

  final String title;
  final List<Assessment> assessments;
  final void Function(Assessment) onPicked;

  /// When set, shows a "Start" button per card; otherwise tapping opens it.
  final String? startLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: assessments.isEmpty
              ? Center(
                  child: Text(
                    'No quizzes are available right now.\nCheck back after your teacher publishes one.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: assessments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final a = assessments[i];
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          child: Icon(
                            Icons.quiz,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          a.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${a.questions.length} question${a.questions.length == 1 ? '' : 's'}',
                        ),
                        trailing: startLabel == null
                            ? const Icon(Icons.chevron_right)
                            : FilledButton.tonal(
                                onPressed: () => onPicked(a),
                                child: Text(startLabel!),
                              ),
                        onTap: startLabel == null ? () => onPicked(a) : null,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Shared quiz engine for solo, duo, and group sessions.
///
/// In duo/group modes every member's answer streams into a live feed
/// that all members can see — the first answer submitted becomes the
/// group's official answer for that question.
class QuizRunnerScreen extends StatefulWidget {
  const QuizRunnerScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.mode,
    required this.mateNames,
    this.practice = false,
    this.activityId,
    this.badgeName,
    this.masteryTarget = 0.8,
    this.finalTask,
  });

  final String title;
  final List<QuizQuestion> questions;
  final RunnerMode mode;
  final List<String> mateNames;
  final bool practice;

  /// Links this attempt to a campaign week.
  final String? activityId;

  /// Shown on the results screen when the mastery target is reached.
  final String? badgeName;
  final double masteryTarget;

  /// Optional sentence-completion bonus used by the Week 8 final mission.
  final FillBlankTask? finalTask;

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

enum RunnerMode { solo, duo, group }

class _Submission {
  _Submission(this.member, this.answerIndex, this.answerText, this.isYou);

  final String member;
  final int answerIndex;
  final String answerText;
  final bool isYou;
  bool correct = false;
}

class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  static const _secondsPerQuestion = 30;

  int _q = 0;
  int _groupScore = 0;
  int _timeLeft = _secondsPerQuestion;

  final List<List<_Submission>> _history = [];
  final List<int> _missed = [];
  List<_Submission> _feed = [];
  int? _groupAnswer;
  bool _youAnswered = false;
  bool _questionLocked = false;
  bool _finished = false;
  bool _finalStage = false;
  bool _bonusSubmitted = false;
  int _bonusPoints = 0;
  List<String?> _blankChoices = const [];
  bool _saved = false;

  /// Simulated teammates: seconds until they submit each question.
  final Map<String, int?> _mateDelays = {};
  final Map<String, int> _mateScores = {};
  int _youCorrect = 0;

  QuizQuestion get _current => widget.questions[_q];

  int get _maxScore =>
      widget.questions.length + (widget.finalTask?.points ?? 0);

  int get _totalScore => _groupScore + _bonusPoints;

  @override
  void initState() {
    super.initState();
    final task = widget.finalTask;
    if (task != null) {
      _blankChoices = List<String?>.filled(task.blankCount, null);
    }
    for (final m in widget.mateNames) {
      _mateScores[m] = 0;
    }
    _scheduleMates();
    _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _scheduleMates() {
    final rand = DateTime.now().microsecondsSinceEpoch;
    var i = 0;
    for (final m in widget.mateNames) {
      // Deterministic-ish spread of answer times between 4 and 22 seconds.
      final delay = 4 + ((rand >> (i * 3)) % 18);
      _mateDelays[m] = delay;
      i++;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _questionLocked) return;
      setState(() {
        if (_timeLeft > 0) _timeLeft--;
        for (final m in widget.mateNames) {
          final d = _mateDelays[m];
          if (d != null) {
            if (d <= 1) {
              _mateDelays[m] = null;
              _submit(m, _simulateMateAnswer(m), isYou: false);
            } else {
              _mateDelays[m] = d - 1;
            }
          }
        }
        if (_timeLeft == 0) _lockQuestion();
      });
    });
  }

  Timer? _ticker;

  /// Simulated teammates answer correctly 55% of the time.
  int _simulateMateAnswer(String mate) {
    final seed = (DateTime.now().microsecondsSinceEpoch + mate.hashCode) % 100;
    if (seed < 55) return _current.correctIndex;
    var wrong =
        (_current.correctIndex + 1 + (seed % 3)) % _current.options.length;
    if (wrong == _current.correctIndex) {
      wrong = (wrong + 1) % _current.options.length;
    }
    return wrong;
  }

  void _submit(String member, int answerIndex, {required bool isYou}) {
    if (_questionLocked) return;
    if (isYou) _youAnswered = true;

    final entry = _Submission(
      member,
      answerIndex,
      _current.options[answerIndex],
      isYou,
    )..correct = answerIndex == _current.correctIndex;
    _feed.add(entry);
    _groupAnswer ??= answerIndex; // First answer submitted is the group's.

    if (isYou) {
      // Resolve as soon as the student answers so Duo/Group feels responsive.
      _lockQuestion();
    } else {
      final everyoneIn =
          _youAnswered && widget.mateNames.every((m) => _mateDelays[m] == null);
      if (everyoneIn) _lockQuestion();
    }
  }

  void _lockQuestion() {
    if (_questionLocked) return;
    _questionLocked = true;
    _ticker?.cancel();

    for (final s in _feed) {
      if (s.correct) {
        _mateScores[s.member] = (_mateScores[s.member] ?? 0) + 1;
        if (s.isYou) _youCorrect++;
      }
    }
    if (_groupAnswer == _current.correctIndex) {
      _groupScore++;
    } else {
      _missed.add(_q);
    }
    _history.add(_feed);
    if (_groupAnswer == _current.correctIndex) {
      SoundService.instance.correct();
    } else {
      SoundService.instance.wrong();
    }
  }

  void _next() {
    if (_q == widget.questions.length - 1) {
      if (widget.finalTask != null && !_finalStage) {
        _ticker?.cancel();
        setState(() => _finalStage = true);
        return;
      }
      _finish();
      return;
    }
    setState(() {
      _q++;
      _feed = [];
      _groupAnswer = null;
      _youAnswered = false;
      _questionLocked = false;
      _timeLeft = _secondsPerQuestion;
      _scheduleMates();
      _startTicker();
    });
  }

  Future<void> _finish() async {
    if (_saved) return;
    _saved = true;
    setState(() {
      _finished = true;
      _finalStage = false;
    });
    _ticker?.cancel();

    final student = AuthService.instance.current;
    if (student != null) {
      await AppStore.instance.addProgress(
        ProgressEntry(
          id: AppStore.instance.newId('prog'),
          studentId: student.id,
          activityTitle: widget.title,
          kind: widget.mode.name,
          score: _totalScore,
          total: _maxScore,
          when: DateTime.now(),
          withMembers: widget.mateNames,
          activityId: widget.activityId,
        ),
      );

      // Award 10 points per correct answer or bonus point.
      final pointsEarned = _totalScore * 10;
      if (pointsEarned > 0) {
        await AppStore.instance.addProgressPoints(student.id, pointsEarned);
        // Refresh the current user so profile shows updated points.
        AuthService.instance.current = AppStore.instance.accounts.firstWhere(
          (a) => a.id == student.id,
        );
      }
    }

    final ratio = _maxScore == 0 ? 0.0 : _totalScore / _maxScore;
    if (ratio >= widget.masteryTarget) {
      SoundService.instance.complete();
    }
  }

  String get _modeLabel => switch (widget.mode) {
    RunnerMode.solo => 'Solo Mode',
    RunnerMode.duo => 'Duo Mode',
    RunnerMode.group => 'Group Mode',
  };

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResults();
    if (_finalStage) return _buildFinalChallenge();

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} · $_modeLabel'),
        actions: [
          if (widget.mode != RunnerMode.solo)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  'Group: $_groupScore/${_q + 1}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > 760;
                final questionArea = _buildQuestionArea(theme);
                final showFeed = widget.mode != RunnerMode.solo;
                if (!wide) {
                  final feedHeight = (c.maxHeight * 0.30).clamp(110.0, 170.0);
                  return Column(
                    children: [
                      Expanded(child: questionArea),
                      if (showFeed) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          key: const ValueKey('quiz-feed-panel'),
                          height: feedHeight,
                          child: _buildFeed(theme),
                        ),
                      ],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: showFeed ? 3 : 1, child: questionArea),
                    if (showFeed) ...[
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 1,
                        child: KeyedSubtree(
                          key: const ValueKey('quiz-feed-panel'),
                          child: _buildFeed(theme),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionArea(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Question ${_q + 1} of ${widget.questions.length}'),
            if (!widget.practice && widget.mode == RunnerMode.solo)
              _CountdownChip(seconds: _timeLeft),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_q + 1) / widget.questions.length,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_current.question, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 24),
                for (var i = 0; i < _current.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OptionTile(
                      text: _current.options[i],
                      state: _optionState(i),
                      onTap: () => setState(
                        () => _submit(
                          AuthService.instance.current?.displayName ?? 'You',
                          i,
                          isYou: true,
                        ),
                      ),
                    ),
                  ),
                if (_questionLocked) ...[
                  const SizedBox(height: 8),
                  Text(
                    _groupAnswer == _current.correctIndex
                        ? 'The group got it right! 🎉'
                        : 'Not this time — correct: ${_current.correctAnswer}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _groupAnswer == _current.correctIndex
                          ? Colors.green.shade700
                          : theme.colorScheme.error,
                    ),
                  ),
                  if (_current.explanation case final explanation?
                      when explanation.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              explanation,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_questionLocked)
          FilledButton(
            onPressed: _next,
            child: Text(
              _q == widget.questions.length - 1
                  ? 'See results'
                  : 'Next question',
            ),
          )
        else if (!_youAnswered)
          Text(
            widget.mode == RunnerMode.solo
                ? 'Pick an answer — $_timeLeft s left'
                : 'Your group answer is the first one submitted!',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  _OptionState _optionState(int i) {
    if (!_questionLocked) return _OptionState.idle;
    if (i == _current.correctIndex) return _OptionState.correct;
    final yourAnswer = _feed.firstWhere(
      (s) => s.isYou,
      orElse: () => _Submission('You', -1, '', true),
    );
    if (yourAnswer.answerIndex == i) return _OptionState.wrong;
    return _OptionState.idle;
  }

  Widget _buildFeed(ThemeData theme) {
    if (widget.mode == RunnerMode.solo) {
      return const SizedBox.shrink();
    }

    final entries = _feed.reversed.toList();

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.live_tv, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Live answer feed',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'LIVE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Demo: teammates answer live from this device',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Text(
                        'Waiting for answers…',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      reverse: true,
                      itemCount: entries.length,
                      itemBuilder: (context, i) {
                        final s = entries[i];
                        return _FeedBubble(submission: s);
                      },
                    ),
            ),
            if (widget.mode == RunnerMode.group) ...[
              const Divider(),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in widget.mateNames)
                    Chip(
                      avatar: Icon(
                        _mateDelays[m] == null
                            ? Icons.check_circle
                            : Icons.hourglass_top,
                        size: 14,
                        color: _mateDelays[m] == null
                            ? Colors.green
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      label: Text(m, style: theme.textTheme.labelSmall),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFinalChallenge() {
    final theme = Theme.of(context);
    final task = widget.finalTask!;
    final canSubmit =
        !_bonusSubmitted && _blankChoices.every((choice) => choice != null);

    var numberedPrompt = task.prompt;
    for (var i = 0; i < task.blankCount; i++) {
      numberedPrompt = numberedPrompt.replaceFirst('{$i}', '[${i + 1}]');
    }

    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} · Final Task')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('🏁', style: TextStyle(fontSize: 44)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                          Text(
                            'Worth ${task.points} bonus points',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 0,
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.45,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      numberedPrompt,
                      style: theme.textTheme.titleMedium?.copyWith(height: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Choose a word for each blank',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < task.blankCount; i++) ...[
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Blank ${i + 1}',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _blankChoices[i],
                        isExpanded: true,
                        hint: const Text('Choose a word'),
                        items: [
                          for (final choice in task.choices)
                            DropdownMenuItem(
                              value: choice,
                              child: Text(choice),
                            ),
                        ],
                        onChanged: _bonusSubmitted
                            ? null
                            : (value) =>
                                  setState(() => _blankChoices[i] = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                if (!_bonusSubmitted)
                  FilledButton.icon(
                    onPressed: canSubmit ? _submitFinalChallenge : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Check my answers'),
                  )
                else ...[
                  Card(
                    elevation: 0,
                    color: _bonusPoints == task.points
                        ? Colors.green.withValues(alpha: 0.12)
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _bonusPoints == task.points
                                    ? Icons.emoji_events
                                    : Icons.lightbulb_outline,
                                color: _bonusPoints == task.points
                                    ? Colors.green.shade700
                                    : theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$_bonusPoints / ${task.points} bonus points',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Correct sentence: ${_completedSentence(task)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: _finish,
                        icon: const Icon(Icons.flag),
                        label: const Text('See final results'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _resetFinalChallenge,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Quiz score: $_groupScore/${widget.questions.length} · '
                  'Mastery target: ${(widget.masteryTarget * 100).round()}%',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitFinalChallenge() {
    final task = widget.finalTask!;
    final points = task.pointsFor(_blankChoices);
    setState(() {
      _bonusPoints = points;
      _bonusSubmitted = true;
    });
    if (points == task.points) {
      SoundService.instance.correct();
    } else {
      SoundService.instance.wrong();
    }
  }

  void _resetFinalChallenge() {
    final task = widget.finalTask!;
    setState(() {
      _bonusPoints = 0;
      _bonusSubmitted = false;
      _blankChoices = List<String?>.filled(task.blankCount, null);
    });
  }

  String _completedSentence(FillBlankTask task) {
    var text = task.prompt;
    for (var i = 0; i < task.answers.length; i++) {
      text = text.replaceFirst('{$i}', task.answers[i]);
    }
    return text;
  }

  Widget _buildResults() {
    final theme = Theme.of(context);
    final total = _maxScore;
    final ratio = total == 0 ? 0.0 : _totalScore / total;
    final mastered = ratio >= widget.masteryTarget;
    final isQuest = widget.activityId != null || widget.badgeName != null;
    final message = ratio == 1
        ? 'Perfect run — outstanding!'
        : mastered
        ? 'Mastery achieved — well done!'
        : isQuest
        ? 'Not yet — reach ${(widget.masteryTarget * 100).round()}% to master this week.'
        : ratio >= 0.6
        ? 'Solid work, team!'
        : 'Review the lessons and go again!';

    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} · Results')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('⚡', style: const TextStyle(fontSize: 52)),
                Text(
                  'Session complete!',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  '$_totalScore / $total',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(message, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '+${_totalScore * 10} progress points',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.amber.shade800,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (isQuest) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (mastered ? Colors.green : theme.colorScheme.primary)
                              .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Icon(
                          mastered ? Icons.verified : Icons.flag_outlined,
                          size: 18,
                          color: mastered
                              ? Colors.green.shade700
                              : theme.colorScheme.primary,
                        ),
                        Text(
                          mastered
                              ? 'Mastery unlocked'
                              : 'Mastery target: ${(widget.masteryTarget * 100).round()}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (widget.badgeName case final badge?) ...[
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    color: mastered
                        ? Colors.amber.withValues(alpha: 0.16)
                        : theme.colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.emoji_events,
                            size: 34,
                            color: mastered
                                ? Colors.amber.shade800
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mastered ? 'Badge unlocked!' : 'Badge locked',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(badge, style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (widget.mateNames.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Member scores',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person),
                          title: const Text('You'),
                          trailing: Text(
                            '${_youCorrect + _bonusPoints} / $total',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        for (final m in widget.mateNames)
                          ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(m),
                            trailing: Text(
                              '${_mateScores[m] ?? 0} / $total',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    if (_missed.isNotEmpty && widget.mode == RunnerMode.solo)
                      OutlinedButton.icon(
                        onPressed: () {
                          final missedQuestions = [
                            for (final i in _missed) widget.questions[i],
                          ];
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => QuizRunnerScreen(
                                title: 'Practice missed · ${widget.title}',
                                questions: missedQuestions,
                                mode: RunnerMode.solo,
                                mateNames: const [],
                                practice: true,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.replay),
                        label: Text('Retry missed (${_missed.length})'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.home),
                      label: const Text('Done'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedBubble extends StatelessWidget {
  const _FeedBubble({required this.submission});

  final _Submission submission;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = submission;

    final color = s.isYou
        ? theme.colorScheme.primary
        : s.correct
        ? Colors.green
        : Colors.orange;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(
              s.isYou ? Icons.person : Icons.smart_toy_outlined,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.isYou ? 'You' : s.member,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    s.answerIndex >= 0
                        ? 'answered: ${s.answerText}'
                        : 'did not answer in time',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (s.answerIndex >= 0)
              Icon(
                s.correct ? Icons.check_circle : Icons.cancel,
                size: 18,
                color: s.correct ? Colors.green : Colors.red,
              ),
          ],
        ),
      ),
    );
  }
}

class _CountdownChip extends StatelessWidget {
  const _CountdownChip({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urgent = seconds <= 10;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (urgent ? Colors.red : theme.colorScheme.primary).withValues(
          alpha: 0.12,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 16,
            color: urgent ? Colors.red : theme.colorScheme.primary,
          ),
          const SizedBox(width: 4),
          Text(
            '$seconds s',
            style: theme.textTheme.labelLarge?.copyWith(
              color: urgent ? Colors.red : theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final (borderColor, textColor, icon) = switch (state) {
      _OptionState.idle => (
        theme.colorScheme.outlineVariant,
        theme.colorScheme.onSurface,
        null,
      ),
      _OptionState.correct => (
        Colors.green,
        Colors.green.shade800,
        Icons.check_circle,
      ),
      _OptionState.wrong => (
        theme.colorScheme.error,
        theme.colorScheme.error,
        Icons.cancel,
      ),
    };

    return OutlinedButton(
      onPressed: state == _OptionState.idle ? onTap : null,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        side: BorderSide(color: borderColor, width: 1.5),
        foregroundColor: textColor,
        backgroundColor: state == _OptionState.correct
            ? Colors.green.withValues(alpha: 0.08)
            : null,
      ),
      child: Row(
        children: [
          Expanded(child: Text(text, style: theme.textTheme.titleMedium)),
          if (icon != null) Icon(icon, color: borderColor),
        ],
      ),
    );
  }
}
