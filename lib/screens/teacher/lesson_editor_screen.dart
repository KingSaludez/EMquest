import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/store.dart';

/// Full-screen editor for a lesson: title, icon, visibility and one or
/// more headed content sections. Used for both new and existing lessons.
class LessonEditorScreen extends StatefulWidget {
  const LessonEditorScreen({super.key, this.lesson});

  /// Existing lesson to edit, or null to create a new one.
  final Lesson? lesson;

  @override
  State<LessonEditorScreen> createState() => _LessonEditorScreenState();
}

class _LessonEditorScreenState extends State<LessonEditorScreen> {
  late final TextEditingController _title = TextEditingController(
    text: widget.lesson?.title ?? '',
  );
  late String _emoji = widget.lesson?.emoji ?? '📘';
  late bool _enabled = widget.lesson?.enabled ?? true;
  final List<_SectionDraft> _sections = [];
  bool _saving = false;

  static const _emojiChoices = ['📘', '⚡', '🧲', '💡', '🌩️', '🔋', '📡', '🔬'];

  bool get _editing => widget.lesson != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.lesson;
    if (existing != null && existing.sections.isNotEmpty) {
      for (final section in existing.sections) {
        _sections.add(
          _SectionDraft(
            heading: section.heading,
            body: section.body,
            imageUrl: section.imageUrl ?? '',
            videoUrl: section.videoUrl ?? '',
          ),
        );
      }
    } else {
      _sections.add(_SectionDraft());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    for (final section in _sections) {
      section.dispose();
    }
    super.dispose();
  }

  void _addSection() {
    setState(() => _sections.add(_SectionDraft()));
  }

  void _removeSection(int index) {
    if (_sections.length == 1) {
      _toast('A lesson needs at least one section.');
      return;
    }
    setState(() {
      _sections.removeAt(index).dispose();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_title.text.trim().isEmpty) {
      _toast('Give the lesson a title first.');
      return;
    }

    final sections = <LessonSection>[];
    for (final draft in _sections) {
      final body = draft.body.text.trim();
      if (body.isEmpty) continue;
      final heading = draft.heading.text.trim();
      sections.add(
        LessonSection(
          heading: heading.isEmpty ? 'Overview' : heading,
          body: body,
          imageUrl: draft.imageUrl.text.trim().isEmpty
              ? null
              : draft.imageUrl.text.trim(),
          videoUrl: draft.videoUrl.text.trim().isEmpty
              ? null
              : draft.videoUrl.text.trim(),
        ),
      );
    }

    if (sections.isEmpty) {
      _toast('Write some lesson content first.');
      return;
    }

    setState(() => _saving = true);
    final existing = widget.lesson;
    final lesson = Lesson(
      id: existing?.id ?? AppStore.instance.newId('lesson'),
      title: _title.text.trim(),
      emoji: _emoji,
      sections: sections,
      assessmentId: existing?.assessmentId,
      enabled: _enabled,
      isCustom: existing?.isCustom ?? true,
    );

    if (_editing) {
      await AppStore.instance.updateLesson(lesson);
    } else {
      await AppStore.instance.addLesson(lesson);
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
        title: Text(_editing ? 'Edit lesson' : 'New lesson'),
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
                  labelText: 'Lesson title',
                  hintText: 'e.g. Magnetic Fields Around Wires',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Lesson icon',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emoji in _emojiChoices)
                    ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 18)),
                      selected: _emoji == emoji,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: SwitchListTile(
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                  title: const Text('Visible to students'),
                  subtitle: Text(
                    _enabled
                        ? 'This lesson appears in the student portal.'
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
                      'Sections (${_sections.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addSection,
                    icon: const Icon(Icons.add),
                    label: const Text('Add section'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < _sections.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SectionCard(
                    index: i,
                    draft: _sections[i],
                    onRemove: () => _removeSection(i),
                  ),
                ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: _addSection,
                icon: const Icon(Icons.add),
                label: const Text('Add another section'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionDraft {
  _SectionDraft({
    String heading = '',
    String body = '',
    String imageUrl = '',
    String videoUrl = '',
  }) : heading = TextEditingController(text: heading),
       body = TextEditingController(text: body),
       imageUrl = TextEditingController(text: imageUrl),
       videoUrl = TextEditingController(text: videoUrl);

  final TextEditingController heading;
  final TextEditingController body;
  final TextEditingController imageUrl;
  final TextEditingController videoUrl;

  void dispose() {
    heading.dispose();
    body.dispose();
    imageUrl.dispose();
    videoUrl.dispose();
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.index,
    required this.draft,
    required this.onRemove,
  });

  final int index;
  final _SectionDraft draft;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Section ${index + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove section',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: onRemove,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Column(
                children: [
                  TextField(
                    controller: draft.heading,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Heading',
                      hintText: 'e.g. Key ideas',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: draft.body,
                    minLines: 3,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Content',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: draft.imageUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Image URL (optional)',
                      hintText: 'https://example.com/diagram.png',
                      prefixIcon: Icon(Icons.image_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: draft.videoUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Video URL (optional)',
                      hintText: 'https://youtube.com/watch?v=...',
                      prefixIcon: Icon(Icons.ondemand_video_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
