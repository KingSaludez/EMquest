import 'package:flutter/material.dart';

import '../models/models.dart';

/// Dialog to build or edit a single multiple-choice question.
Future<QuizQuestion?> showQuestionEditorDialog(
  BuildContext context, {
  QuizQuestion? initial,
}) {
  return showDialog<QuizQuestion>(
    context: context,
    builder: (_) => _QuestionEditorDialog(initial: initial),
  );
}

class _QuestionEditorDialog extends StatefulWidget {
  const _QuestionEditorDialog({this.initial});

  final QuizQuestion? initial;

  @override
  State<_QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<_QuestionEditorDialog> {
  late final _question = TextEditingController(
    text: widget.initial?.question ?? '',
  );
  late final _options = List.generate(4, (i) {
    final options = widget.initial?.options ?? const <String>[];
    return TextEditingController(text: i < options.length ? options[i] : '');
  });
  late final _explanation = TextEditingController(
    text: widget.initial?.explanation ?? '',
  );
  late int _correct = widget.initial?.correctIndex ?? 0;

  bool get _editing => widget.initial != null;

  @override
  void dispose() {
    _question.dispose();
    _explanation.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_question.text.trim().isEmpty) return;
    if (_options.any((c) => c.text.trim().isEmpty)) return;
    final explanation = _explanation.text.trim();
    Navigator.pop(
      context,
      QuizQuestion(
        question: _question.text.trim(),
        options: _options.map((c) => c.text.trim()).toList(),
        correctIndex: _correct,
        explanation: explanation.isEmpty ? null : explanation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(_editing ? 'Edit question' : 'Add question'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _question,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Question text',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Options — pick the correct one',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      RadioGroup<int>(
                        groupValue: _correct,
                        onChanged: (v) => setState(() => _correct = v ?? 0),
                        child: Radio<int>(value: i),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _options[i],
                          decoration: InputDecoration(
                            labelText: 'Option ${i + 1}',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: _explanation,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Explanation (optional)',
                  helperText: 'Shown to students after they answer.',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: Text(_editing ? 'Save' : 'Add')),
      ],
    );
  }
}
