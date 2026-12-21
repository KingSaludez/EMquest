import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/store.dart';

/// Teacher CRUD for student accounts.
class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    await AppStore.instance.refreshFromCloud();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _openEditor([Account? account]) async {
    final result = await showDialog<_StudentForm>(
      context: context,
      builder: (_) => _StudentEditorDialog(
        existing: account,
        isCloud: AppConfig.hasSupabase,
      ),
    );
    if (result == null || !mounted) return;

    setState(() => _busy = true);
    try {
      if (account == null) {
        await _createStudent(result);
      } else {
        await _updateStudent(account, result);
      }
      await AppStore.instance.refreshFromCloud();
      if (mounted) setState(() {});
    } catch (error) {
      _toast(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createStudent(_StudentForm form) async {
    if (AppConfig.hasSupabase) {
      final secondary = SupabaseClient(
        AppConfig.supabaseUrl,
        AppConfig.supabasePublishableKey,
      );
      final response = await secondary.auth.signUp(
        email: AuthService.emailForUsername(form.username),
        password: form.password,
        data: {
          'username': form.username,
          'display_name': form.displayName,
          'role': Role.student.name,
        },
      );
      if (response.session == null) {
        throw Exception(
          'Email confirmation is still enabled in Supabase. Turn it off first.',
        );
      }
      final user = response.user;
      if (user == null) {
        throw Exception('Could not create the student account.');
      }
      await secondary
          .from('profiles')
          .update({'progress_points': 50})
          .eq('id', user.id);
    } else {
      await AppStore.instance.addAccount(
        Account(
          id: AppStore.instance.newId('acc'),
          username: form.username,
          password: form.password,
          displayName: form.displayName,
          role: Role.student,
          progressPoints: 50,
        ),
      );
    }
    _toast('${form.username} created with 50 welcome points.');
  }

  Future<void> _updateStudent(Account account, _StudentForm form) async {
    if (AppConfig.hasSupabase) {
      await Supabase.instance.client
          .from('profiles')
          .update({'display_name': form.displayName})
          .eq('id', account.id);
      _toast('Display name updated. Cloud passwords are managed by Supabase.');
    } else {
      await AppStore.instance.updateAccount(
        account.copyWith(
          displayName: form.displayName,
          password: form.password,
        ),
      );
      _toast('${account.username} updated.');
    }
  }

  Future<void> _deleteStudent(Account account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove student?'),
        content: Text(
          AppConfig.hasSupabase
              ? 'Remove ${account.displayName} from EMQuest? The Supabase Auth '
                    'identity will remain and must be deleted separately from '
                    'the Supabase dashboard if you want it fully gone.'
              : 'Delete ${account.displayName} (${account.username})? Their '
                    'groups, scores, and quest progress will also be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      if (AppConfig.hasSupabase) {
        await Supabase.instance.client
            .from('profiles')
            .delete()
            .eq('id', account.id);
      } else {
        await AppStore.instance.deleteAccount(account.id);
      }
      await AppStore.instance.refreshFromCloud();
      if (mounted) setState(() {});
    } catch (error) {
      _toast('Could not remove the student: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final students = AppStore.instance.students;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students'),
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
        onPressed: _busy ? null : () => _openEditor(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New student'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: students.isEmpty
              ? Center(
                  child: Text(
                    _busy ? 'Loading students...' : 'No student accounts yet.\nTap New student to create one.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  itemCount: students.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final student = students[index];
                    final group = AppStore.instance.groupForStudent(student.id);
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.14,
                          ),
                          child: Text(
                            student.displayName.isEmpty
                                ? '?'
                                : student.displayName.characters.first
                                      .toUpperCase(),
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(
                          student.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '@${student.username} · '
                          '${group?.name ?? 'No group'} · '
                          '${student.progressPoints} pts',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit student',
                              onPressed: () => _openEditor(student),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Remove student',
                              onPressed: () => _deleteStudent(student),
                              icon: const Icon(Icons.delete_outline),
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

class _StudentForm {
  const _StudentForm({
    required this.displayName,
    required this.username,
    required this.password,
  });

  final String displayName;
  final String username;
  final String password;
}

class _StudentEditorDialog extends StatefulWidget {
  const _StudentEditorDialog({required this.existing, required this.isCloud});

  final Account? existing;
  final bool isCloud;

  @override
  State<_StudentEditorDialog> createState() => _StudentEditorDialogState();
}

class _StudentEditorDialogState extends State<_StudentEditorDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.displayName ?? '',
  );
  late final TextEditingController _username = TextEditingController(
    text: widget.existing?.username ?? '',
  );
  late final TextEditingController _password = TextEditingController(
    text: widget.existing?.password ?? '',
  );
  bool _obscure = true;

  bool get _editing => widget.existing != null;
  bool get _passwordEditable => !widget.isCloud || !_editing;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final username = _username.text.trim();
    final password = _password.text;
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter the student name.')));
      return;
    }
    if (!_editing && username.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username must be at least 3 characters.'),
        ),
      );
      return;
    }
    if ((!_editing || _passwordEditable) && password.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 5 characters.'),
        ),
      );
      return;
    }
    Navigator.pop(
      context,
      _StudentForm(displayName: name, username: username, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(_editing ? 'Edit student' : 'New student'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Student name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _username,
                enabled: !_editing,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                enabled: _passwordEditable,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  helperText: widget.isCloud && _editing
                      ? 'Cloud passwords are managed by Supabase Auth.'
                      : null,
                  suffixIcon: IconButton(
                    onPressed: _passwordEditable
                        ? () => setState(() => _obscure = !_obscure)
                        : null,
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
              ),
              if (widget.isCloud && !_editing) ...[
                const SizedBox(height: 10),
                Text(
                  'This creates a Supabase Auth account and a profile. '
                  'The student can log in with the username and password.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(_editing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
