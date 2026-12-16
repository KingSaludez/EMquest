import 'package:flutter/material.dart';

import '../../data/em_content.dart';
import '../../models/models.dart';
import '../../services/store.dart';
import '../../widgets/confirm_delete.dart';
import 'assessment_builder_screen.dart';

/// Teacher builds quizzes and controls visibility.
class ManageAssessmentsScreen extends StatefulWidget {
  const ManageAssessmentsScreen({super.key});

  @override
  State<ManageAssessmentsScreen> createState() =>
      _ManageAssessmentsScreenState();
}

class _ManageAssessmentsScreenState extends State<ManageAssessmentsScreen> {
  Future<void> _openBuilder([Assessment? assessment]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AssessmentBuilderScreen(assessment: assessment),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _deleteAssessment(Assessment assessment) async {
    final linkedToLesson = AppStore.instance.lessons.any(
      (l) => l.assessmentId == assessment.id,
    );
    final confirmed = await confirmDelete(
      context,
      itemLabel: 'quiz',
      name: assessment.title,
      extraWarning: linkedToLesson
          ? 'A lesson links to this quiz, so its quiz button will disappear.'
          : null,
    );
    if (!confirmed || !mounted) return;
    await AppStore.instance.deleteAssessment(assessment.id);
    if (mounted) setState(() {});
  }

  Future<void> _restoreBuiltIns() async {
    final existing = AppStore.instance.assessments.map((a) => a.id).toSet();
    final missing = kAssessments
        .where((a) => !existing.contains(a.id))
        .toList();
    for (final assessment in missing) {
      await AppStore.instance.addAssessment(assessment);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          missing.isEmpty
              ? 'All built-in quizzes are already in the list.'
              : 'Restored ${missing.length} built-in '
                    '${missing.length == 1 ? 'quiz' : 'quizzes'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assessments = AppStore.instance.assessments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Assessments'),
        actions: [
          IconButton(
            tooltip: 'Restore built-in quizzes',
            icon: const Icon(Icons.restore),
            onPressed: _restoreBuiltIns,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBuilder,
        icon: const Icon(Icons.add),
        label: const Text('New quiz'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: assessments.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No quizzes yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Build a quiz question by question and publish it '
                          'when it is ready.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _openBuilder,
                          icon: const Icon(Icons.add),
                          label: const Text('Build a quiz'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  itemCount: assessments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final assessment = assessments[i];
                    return _AssessmentCard(
                      assessment: assessment,
                      onOpen: () => _openBuilder(assessment),
                      onToggle: (v) async {
                        await AppStore.instance.setAssessmentEnabled(
                          assessment.id,
                          v,
                        );
                        setState(() {});
                      },
                      onDelete: () => _deleteAssessment(assessment),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({
    required this.assessment,
    required this.onOpen,
    required this.onToggle,
    required this.onDelete,
  });

  final Assessment assessment;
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
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.quiz, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assessment.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${assessment.questions.length} questions'
                          ' · ${assessment.enabled ? 'published' : 'hidden'}'
                          ' · ${assessment.isCustom ? 'custom' : 'built-in'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(value: assessment.enabled, onChanged: onToggle),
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
