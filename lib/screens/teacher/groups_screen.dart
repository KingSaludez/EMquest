import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/store.dart';

/// Teacher picks students and forms them into named groups.
///
/// A 2-member group enables Duo Mode for those students; 3+ members
/// enables Group Mode with the shared live answer feed.
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final Set<String> _selected = {};
  final Map<String, String> _groupOfStudent = {};

  @override
  void initState() {
    super.initState();
    _rebuildIndex();
  }

  void _rebuildIndex() {
    _groupOfStudent.clear();
    for (final g in AppStore.instance.groups) {
      for (final id in g.memberIds) {
        _groupOfStudent[id] = g.name;
      }
    }
  }

  Future<void> _createGroup() async {
    final students = AppStore.instance.students.where(
      (s) => _selected.contains(s.id),
    );
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('New group (${_selected.length} members)'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Group name',
            hintText: 'e.g. Team Faraday',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name == null || name.trim().isEmpty) return;

    // Remove members from any previous group, then add the new group.
    for (final g in AppStore.instance.groups.toList()) {
      final overlap = g.memberIds.any(_selected.contains);
      if (overlap) {
        await AppStore.instance.updateGroupMembers(
          g.id,
          g.memberIds.where((id) => !_selected.contains(id)).toList(),
        );
      }
    }
    await AppStore.instance.addGroup(
      Group(
        id: AppStore.instance.newId('group'),
        name: name.trim(),
        memberIds: students.map((s) => s.id).toList(),
      ),
    );

    setState(() {
      _selected.clear();
      _rebuildIndex();
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Group "$name" created.')));
  }

  Future<void> _deleteGroup(Group g) async {
    await AppStore.instance.deleteGroup(g.id);
    setState(_rebuildIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final students = AppStore.instance.students;
    final groups = AppStore.instance.groups;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Groups')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selected.isEmpty ? null : _createGroup,
        icon: const Icon(Icons.group_add),
        label: Text('Group ${_selected.length} selected'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Current groups', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Duo = 2 members · Group = 3 or more',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (groups.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No groups yet. Select students below and tap "Group N selected".',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                for (final g in groups)
                  Card(
                    elevation: 0,
                    color: theme.colorScheme.surfaceContainerLow,
                    child: ListTile(
                      leading: Icon(
                        g.memberIds.length == 2
                            ? Icons.sports_mma
                            : Icons.groups,
                      ),
                      title: Text(g.name),
                      subtitle: Text(
                        g.memberIds.map(_nameOf).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chip(
                            label: Text(
                              '${g.memberIds.length} ${g.memberIds.length == 2 ? '(duo)' : '(group)'}',
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            tooltip: 'Delete group',
                            onPressed: () => _deleteGroup(g),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
              const Divider(height: 40),
              Text('Students', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Select at least two students, then create their group.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  children: [
                    for (final s in students)
                      CheckboxListTile(
                        value: _selected.contains(s.id),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            _selected.add(s.id);
                          } else {
                            _selected.remove(s.id);
                          }
                        }),
                        title: Text(s.displayName),
                        subtitle: Text(
                          _groupOfStudent[s.id] == null
                              ? 'No group'
                              : 'In ${_groupOfStudent[s.id]}',
                        ),
                        secondary: const Icon(Icons.person_outline),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  String _nameOf(String id) {
    for (final a in AppStore.instance.accounts) {
      if (a.id == id) return a.displayName;
    }
    return 'Unknown';
  }
}
