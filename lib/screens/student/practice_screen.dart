import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/store.dart';
import 'quiz_runner_screen.dart';

/// Short untimed drills created by the teacher, with instant feedback.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final challenges = AppStore.instance.challenges
        .where((c) => c.enabled)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Practice')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: challenges.isEmpty
              ? const Center(child: Text('No practice drills yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: challenges.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final c = challenges[i];
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(c.description),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                ...difficultyStars(c.difficulty),
                                Text(
                                  '${c.questions.length} questions',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonal(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => QuizRunnerScreen(
                                      title: c.title,
                                      questions: c.questions,
                                      mode: RunnerMode.solo,
                                      mateNames: const [],
                                      practice: true,
                                    ),
                                  ),
                                ),
                                child: const Text('Practice'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
