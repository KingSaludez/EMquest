import 'package:flutter/material.dart';

import '../../data/em_content.dart';
import '../../models/models.dart';
import '../../services/store.dart';
import '../../widgets/confirm_delete.dart';
import '../../widgets/question_editor.dart';

/// Teacher builds and manages short practice drills with a star difficulty.
class ManageChallengesScreen extends StatefulWidget {
  const ManageChallengesScreen({super.key});

  @override
  State<ManageChallengesScreen> createState() => _ManageChallengesScreenState();
}

class _ManageChallengesScreenState extends State<ManageChallengesScreen> {
  Future<void> _openEditor([Challenge? challenge]) async {
    final title = TextEditingController(text: challenge?.title ?? '');
    final description = TextEditingController(
      text: challenge?.description ?? '',
    );
    var difficulty = challenge?.difficulty ?? 2;
    var published = challenge?.enabled ?? true;
    final questions = List<QuizQuestion>.of(challenge?.questions ?? const []);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(
            challenge == null ? 'New practice drill' : 'Edit practice drill',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: title,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setLocal(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: description,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Short description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Difficulty:'),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 1, label: Text('★')),
                          ButtonSegment(value: 2, label: Text('★★')),
                          ButtonSegment(value: 3, label: Text('★★★')),
                        ],
                        selected: {difficulty},
                        onSelectionChanged: (s) =>
                            setLocal(() => difficulty = s.first),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: published,
                    onChanged: (v) => setLocal(() => published = v),
                    title: const Text('Published to students'),
                    subtitle: Text(
                      published
                          ? 'Students can open this drill now.'
                          : 'Hidden until you publish it.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Questions (${questions.length})'),
                  const SizedBox(height: 4),
                  for (var i = 0; i < questions.length; i++)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${i + 1}.'),
                      title: Text(questions[i].question),
                      onTap: () async {
                        final edited = await showQuestionEditorDialog(
                          context,
                          initial: questions[i],
                        );
                        if (edited != null) {
                          setLocal(() => questions[i] = edited);
                        }
                      },
                      trailing: IconButton(
                        tooltip: 'Remove question',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => setLocal(() => questions.removeAt(i)),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final question = await showQuestionEditorDialog(context);
                      if (question != null) {
                        setLocal(() => questions.add(question));
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add question'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    questions.isEmpty
                        ? 'Add at least one question to save this drill.'
                        : 'Tap a question to edit it.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: title.text.trim().isEmpty || questions.isEmpty
                  ? null
                  : () => Navigator.pop(context, true),
              child: Text(challenge == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final drill = Challenge(
        id: challenge?.id ?? AppStore.instance.newId('chal'),
        title: title.text.trim(),
        description: description.text.trim().isEmpty
            ? 'Practice drill'
            : description.text.trim(),
        difficulty: difficulty,
        questions: List.of(questions),
        enabled: published,
        isCustom: challenge?.isCustom ?? true,
      );
      if (challenge == null) {
        await AppStore.instance.addChallenge(drill);
      } else {
        await AppStore.instance.updateChallenge(drill);
      }
      if (mounted) setState(() {});
    }
  }

  Future<void> _deleteChallenge(Challenge challenge) async {
    final confirmed = await confirmDelete(
      context,
      itemLabel: 'practice drill',
      name: challenge.title,
      extraWarning: 'Students will no longer see this drill.',
    );
    if (!confirmed || !mounted) return;
    await AppStore.instance.deleteChallenge(challenge.id);
    if (mounted) setState(() {});
  }

  Future<void> _restoreBuiltIns() async {
    final existing = AppStore.instance.challenges.map((c) => c.id).toSet();
    final missing = kChallenges.where((c) => !existing.contains(c.id)).toList();
    for (final challenge in missing) {
      await AppStore.instance.addChallenge(challenge);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          missing.isEmpty
              ? 'All built-in drills are already in the list.'
              : 'Restored ${missing.length} built-in '
                    '${missing.length == 1 ? 'drill' : 'drills'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final challenges = AppStore.instance.challenges;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Practice & Challenges'),
        actions: [
          IconButton(
            tooltip: 'Restore built-in drills',
            icon: const Icon(Icons.restore),
            onPressed: _restoreBuiltIns,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add),
        label: const Text('New drill'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: challenges.isEmpty
              ? _EmptyDrills(onCreate: _openEditor)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  itemCount: challenges.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final challenge = challenges[i];
                    return _ChallengeCard(
                      challenge: challenge,
                      onOpen: () => _openEditor(challenge),
                      onToggle: (v) async {
                        await AppStore.instance.setChallengeEnabled(
                          challenge.id,
                          v,
                        );
                        setState(() {});
                      },
                      onDelete: () => _deleteChallenge(challenge),
                    );
                  },
                ),
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
  });

  final Challenge challenge;
  final VoidCallback onOpen;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ...difficultyStars(challenge.difficulty),
                            const SizedBox(width: 6),
                            Text(
                              challenge.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          challenge.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${challenge.questions.length} questions'
                          ' · ${challenge.enabled ? 'published' : 'hidden'}'
                          ' · ${challenge.isCustom ? 'custom' : 'built-in'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(value: challenge.enabled, onChanged: onToggle),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDrills extends StatelessWidget {
  const _EmptyDrills({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_esports_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'No practice drills yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Build a short drill with a few questions, or restore the '
              'built-in EMQuest drills.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create a drill'),
            ),
          ],
        ),
      ),
    );
  }
}
