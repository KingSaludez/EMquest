import 'package:flutter/material.dart';

import '../../config/app_config.dart';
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
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _rebuildIndex();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    await AppStore.instance.refreshFromCloud();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _rebuildIndex();
    });
  }

  void _rebuildIndex() {
    _groupOfStudent.clear();
    for (final g in AppStore.instance.groups) {
      for (final id in g.memberIds) {
        _groupOfStudent[id] = g.name;
      }
    }
  }

  Future<void> _removeFromOtherGroups(
    Set<String> memberIds, {
    String? exceptId,
  }) async {
    for (final g in AppStore.instance.groups.toList()) {
      if (g.id == exceptId) continue;
      if (!g.memberIds.any(memberIds.contains)) continue;
      final remaining = g.memberIds
          .where((id) => !memberIds.contains(id))
          .toList();
      if (remaining.isEmpty) {
        await AppStore.instance.deleteGroup(g.id);
      } else {
        await AppStore.instance.updateGroupMembers(g.id, remaining);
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
    await _removeFromOtherGroups(_selected);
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete group?'),
        content: Text(
          'Remove "${g.name}"? Its members will no longer be in this team.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await AppStore.instance.deleteGroup(g.id);
    if (!mounted) return;
    setState(_rebuildIndex);
  }

  Future<void> _editGroup(Group group) async {
    final name = TextEditingController(text: group.name);
    final selected = group.memberIds.toSet();
    final students = AppStore.instance.students;

    final changed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit ${group.name}'),
          content: SizedBox(
            width: 430,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Group name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Members (${selected.length})',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  for (final s in students)
                    CheckboxListTile(
                      dense: true,
                      value: selected.contains(s.id),
                      onChanged: (value) => setDialogState(() {
                        if (value == true) {
                          selected.add(s.id);
                        } else {
                          selected.remove(s.id);
                        }
                      }),
                      title: Text(s.displayName),
                      subtitle: Text('@${s.username}'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final clean = name.text.trim();
    if (changed != true || !mounted) return;
    if (clean.isEmpty) {
      _toast('Give the group a name.');
      return;
    }
    if (selected.length < 2) {
      _toast('A group needs at least two students.');
      return;
    }

    await _removeFromOtherGroups(selected, exceptId: group.id);
    await AppStore.instance.updateGroup(
      Group(id: group.id, name: clean, memberIds: selected.toList()),
    );
    if (!mounted) return;
    setState(_rebuildIndex);
    _toast('Group updated.');
  }

  void _showPassword(Account account) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Password - ${account.username}'),
        content: account.password.isEmpty
            ? const Text(
                'This account uses Supabase Auth. Passwords are securely hashed '
                'and cannot be viewed by the teacher. If a student forgets it, '
                'reset it from the Supabase dashboard or have the student use '
                'the password reset flow.',
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Username: ${account.username}'),
                  const SizedBox(height: 10),
                  const Text('Password:'),
                  const SizedBox(height: 4),
                  SelectableText(
                    account.password,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteAccount(Account account) async {
    if (AppConfig.hasSupabase) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cloud account'),
          content: Text(
            '${account.username} is managed by Supabase Auth. A teacher '
            'cannot delete it from the app. You can remove them from your '
            'groups here, or delete the account from the Supabase dashboard.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: Text(
          'Delete ${account.displayName} (${account.username})? Their groups, '
          'scores, and quest progress on this device will also be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await AppStore.instance.deleteAccount(account.id);
    if (!mounted) return;
    setState(_rebuildIndex);
    _toast('${account.username} deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final students = AppStore.instance.students;
    final groups = AppStore.instance.groups;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Groups'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _busy ? null : _refresh,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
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
                        '${g.memberIds.length} members · '
                        '${g.memberIds.map(_nameOf).join(', ')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit group',
                            onPressed: () => _editGroup(g),
                            icon: const Icon(Icons.edit_outlined),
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
                          '@${s.username} · '
                          '${_groupOfStudent[s.id] == null ? 'No group' : 'In ${_groupOfStudent[s.id]}'}',
                        ),
                        secondary: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'View password',
                              onPressed: () => _showPassword(s),
                              icon: const Icon(Icons.visibility_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete account',
                              onPressed: () => _deleteAccount(s),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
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
