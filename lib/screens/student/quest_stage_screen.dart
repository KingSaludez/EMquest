import 'package:flutter/material.dart';

import '../../models/models.dart';
import 'simulator_screen.dart';

/// Guided Explore and Simulate stage for one campaign week.
class QuestStageScreen extends StatelessWidget {
  const QuestStageScreen({
    super.key,
    required this.week,
    required this.simulation,
  });

  final QuestWeek week;
  final bool simulation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = simulation ? week.simulateTitle : week.exploreTitle;
    final intro = simulation ? week.simulateIntro : week.exploreIntro;
    final prompts = simulation ? week.simulatePrompts : week.exploreSteps;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          simulation
              ? 'Simulate · Week ${week.number}'
              : 'Explore · Week ${week.number}',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      simulation ? Icons.science : Icons.explore,
                      color: theme.colorScheme.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          simulation
                              ? 'Try the idea, change a variable, and explain what happens.'
                              : 'Work through the steps, then check your thinking.',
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
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    intro,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                simulation ? 'Simulation prompts' : 'Mission steps',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < prompts.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            prompts[i],
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!simulation) ...[
                const SizedBox(height: 18),
                Text(
                  'Check your understanding',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                for (final check in week.exploreChecks)
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: theme.colorScheme.surfaceContainerLow,
                    child: ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      leading: Icon(
                        Icons.help_outline,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(check.question),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              check.answer,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ] else ...[
                const SizedBox(height: 18),
                Card(
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Simulator tip',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'The current EM Simulator focuses on electric fields and '
                          "Ohm's law. Use it to explore how charged particles create "
                          'fields, then connect that idea to the wave model in this '
                          'week’s lesson.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => SimulatorScreen(
                                contextLabel:
                                    'Week ${week.number} · ${week.simulateTitle}',
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Open EM Simulator'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.check),
                label: Text(
                  simulation ? 'Back to the week' : 'I explored this',
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
