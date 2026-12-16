import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/store.dart';
import '../../widgets/question_editor.dart';

/// Full-screen quiz builder: title, questions and visibility. Works for new
/// quizzes and for editing an existing one.
class AssessmentBuilderScreen extends StatefulWidget {
  const AssessmentBuilderScreen({super.key, this.assessment});

  /// Existing quiz to edit, or null to create a new one.
  final Assessment? assessment;

  @override
  State<AssessmentBuilderScreen> createState() =>
      _AssessmentBuilderScreenState();
}

class _AssessmentBuilderScreenState extends State<AssessmentBuilderScreen> {
  late final TextEditingController _title = TextEditingController(
    text: widget.assessment?.title ?? '',
  );
  late final List<QuizQuestion> _questions = [...?widget.assessment?.questions];
  late bool _enabled = widget.assessment?.enabled ?? true;
  bool _saving = false;

  bool get _editing => widget.assessment != null;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _addQuestion() async {
    final question = await showQuestionEditorDialog(context);
    if (question == null || !mounted) return;
    setState(() => _questions.add(question));
  }

  Future<void> _editQuestion(int index) async {
    final question = await showQuestionEditorDialog(
      context,
      initial: _questions[index],
    );
    if (question == null || !mounted) return;
    setState(() => _questions[index] = question);
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      _toast('Give the quiz a title first.');
      return;
    }
    if (_questions.isEmpty) {
      _toast('Add at least one question.');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    final assessment = Assessment(
      id: widget.assessment?.id ?? AppStore.instance.newId('asm'),
      title: _title.text.trim(),
      questions: List.of(_questions),
      enabled: _enabled,
      isCustom: widget.assessment?.isCustom ?? true,
    );

    if (_editing) {
      await AppStore.instance.updateAssessment(assessment);
    } else {
      await AppStore.instance.addAssessment(assessment);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit assessment' : 'New assessment'),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check),
            label: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              TextField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Assessment title',
                  hintText: 'e.g. Week 2 — EM Spectrum Check',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: SwitchListTile(
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                  title: const Text('Published to students'),
                  subtitle: Text(
                    _enabled
                        ? 'This quiz appears in the student portal.'
                        : 'Hidden from students until you publish it.',
                  ),
                  secondary: Icon(
                    _enabled ? Icons.visibility : Icons.visibility_off,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Questions (${_questions.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'Answer key included',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _addQuestion,
                    icon: const Icon(Icons.add),
                    label: const Text('Add question'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_questions.isEmpty)
                _EmptyQuestions(onWrite: _addQuestion)
              else
                for (var i = 0; i < _questions.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _QuestionCard(
                      index: i,
                      question: _questions[i],
                      onTap: () => _editQuestion(i),
                      onEdit: () => _editQuestion(i),
                      onRemove: () => setState(() => _questions.removeAt(i)),
                    ),
                  ),
              if (_questions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _addQuestion,
                    icon: const Icon(Icons.add),
                    label: const Text('Add another question'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyQuestions extends StatelessWidget {
  const _EmptyQuestions({required this.onWrite});

  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.quiz_outlined, size: 44, color: theme.colorScheme.primary),
          const SizedBox(height: 10),
          Text(
            'No questions yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first multiple-choice question with four options and '
            'mark the correct one.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onWrite,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Write a question'),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.onTap,
    required this.onEdit,
    required this.onRemove,
  });

  final int index;
  final QuizQuestion question;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 14,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            '${index + 1}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          question.question,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Answer: ${question.options[question.correctIndex]}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit question',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Remove question',
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
