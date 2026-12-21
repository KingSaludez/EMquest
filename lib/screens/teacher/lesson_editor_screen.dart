import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_config.dart';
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

  String _mimeFor(String extension) {
    return switch (extension) {
      'png' => 'image/png',
      'jpg' || 'jpeg' => 'image/jpeg',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'webm' => 'video/webm',
      'mov' => 'video/quicktime',
      'm4v' => 'video/x-m4v',
      _ => 'application/octet-stream',
    };
  }

  Future<void> _pickMedia(_SectionDraft draft, {required bool video}) async {
    if (!AppConfig.hasSupabase) {
      _toast('File upload needs the Supabase cloud build.');
      return;
    }
    if (draft.uploading) return;

    final extensions = video
        ? ['mp4', 'webm', 'mov', 'm4v']
        : ['png', 'jpg', 'jpeg', 'gif', 'webp'];
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (files.isEmpty) return;

    final file = files.single;
    final bytes = await file.readAsBytes();
    if (bytes.length > 50 * 1024 * 1024) {
      _toast('Choose a file smaller than 50 MB.');
      return;
    }

    setState(() => draft.uploading = true);
    try {
      final extension = (file.extension ?? (video ? 'mp4' : 'png'))
          .toLowerCase();
      final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final path = 'lessons/${DateTime.now().microsecondsSinceEpoch}_$safeName';
      final storage = Supabase.instance.client.storage;
      await storage
          .from('lesson-media')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: _mimeFor(extension)),
          );
      final publicUrl = storage.from('lesson-media').getPublicUrl(path);
      if (!mounted) return;
      setState(() {
        if (video) {
          draft.videoUrl.text = publicUrl;
        } else {
          draft.imageUrl.text = publicUrl;
        }
      });
      _toast(video ? 'Video added.' : 'Image added.');
    } catch (_) {
      _toast(
        'Upload failed. Make sure the lesson-media bucket exists and you are online.',
      );
    } finally {
      if (mounted) setState(() => draft.uploading = false);
    }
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
                    onPickImage: () => _pickMedia(_sections[i], video: false),
                    onPickVideo: () => _pickMedia(_sections[i], video: true),
                    onRemoveImage: () =>
                        setState(() => _sections[i].imageUrl.clear()),
                    onRemoveVideo: () =>
                        setState(() => _sections[i].videoUrl.clear()),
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
  bool uploading = false;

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
    required this.onPickImage,
    required this.onPickVideo,
    required this.onRemoveImage,
    required this.onRemoveVideo,
  });

  final int index;
  final _SectionDraft draft;
  final VoidCallback onRemove;
  final VoidCallback onPickImage;
  final VoidCallback onPickVideo;
  final VoidCallback onRemoveImage;
  final VoidCallback onRemoveVideo;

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
                  Row(
                    children: [
                      Icon(
                        Icons.perm_media_outlined,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Lesson media',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: draft.uploading ? null : onPickImage,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(
                          draft.imageUrl.text.isEmpty
                              ? 'Add image'
                              : 'Replace image',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: draft.uploading ? null : onPickVideo,
                        icon: const Icon(Icons.video_library_outlined),
                        label: Text(
                          draft.videoUrl.text.isEmpty
                              ? 'Add video'
                              : 'Replace video',
                        ),
                      ),
                    ],
                  ),
                  if (draft.uploading) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 4),
                    Text(
                      'Uploading media...',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (draft.imageUrl.text.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          Image.network(
                            draft.imageUrl.text,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              height: 120,
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: IconButton.filledTonal(
                              tooltip: 'Remove image',
                              onPressed: onRemoveImage,
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (draft.videoUrl.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.ondemand_video, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Video attached',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove video',
                            visualDensity: VisualDensity.compact,
                            onPressed: onRemoveVideo,
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'Images and videos upload to EMQuest cloud storage.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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
