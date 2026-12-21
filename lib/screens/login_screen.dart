import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/music_service.dart';
import '../../services/store.dart';
import '../widgets/app_backdrop.dart';
import 'student/student_dashboard.dart';
import 'teacher/teacher_dashboard.dart';

/// Cyber-styled sign in / create account over the EMQuest artwork.
///
/// The same design serves both the Student and Teacher portals —
/// only the role selector at the top changes.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _displayName = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _creating = false;
  bool _busy = false;
  bool _obscure = true;
  bool _remember = true;
  Role _role = Role.student;

  static const _cyan = Color(0xFF40C4FF);

  @override
  void initState() {
    super.initState();
    final remembered = AppStore.instance.rememberedUsername;
    if (remembered != null) {
      _username.text = remembered;
    } else {
      _remember = false;
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _displayName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    MusicService.instance.start();
    setState(() => _busy = true);

    final auth = AuthService.instance;
    try {
      if (_creating) {
        await auth.createAccount(
          username: _username.text,
          password: _password.text,
          displayName: _displayName.text,
          role: _role,
        );
      } else {
        await auth.signIn(
          username: _username.text,
          password: _password.text,
          role: _role,
        );
      }
      await AppStore.instance.setRememberedUsername(
        _remember ? _username.text.trim() : null,
      );
      if (!mounted) return;
      final dashboard = auth.current!.role == Role.student
          ? const StudentDashboard()
          : const TeacherDashboard();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => dashboard),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showPasswordHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot password?'),
        content: const Text(
          'This demo keeps accounts on this device only. '
          'All demo accounts use the password "quest123".\n\n'
          'Password reset will arrive with the online backend update.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : theme.colorScheme.onSurface;
    final muted = isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant;
    final faint = isDark ? Colors.white54 : theme.colorScheme.outline;
    final divider = isDark ? Colors.white24 : theme.colorScheme.outlineVariant;
    final accent = isDark ? _cyan : theme.colorScheme.primary;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Clear branding above the form, where it can be seen.
                      Center(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: _cyan.withValues(alpha: 0.30),
                                blurRadius: 30,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/emquest_logo.png',
                            width: 96,
                            height: 96,
                            filterQuality: FilterQuality.high,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(child: _buildRoleToggle(theme)),
                      const SizedBox(height: 22),
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: isDark
                              ? const [
                                  _cyan,
                                  Color(0xFF7C4DFF),
                                  Color(0xFFE040FB),
                                  Color(0xFFFFC107),
                                ]
                              : const [
                                  Color(0xFF1565C0),
                                  Color(0xFF6A1B9A),
                                  Color(0xFFAD1457),
                                  Color(0xFFEF6C00),
                                ],
                        ).createShader(bounds),
                        child: Text(
                          _creating ? 'JOIN EMQUEST!' : 'WELCOME BACK!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _creating ? 'Create your account and start the quest.' : 'Continue your journey through the\nelectromagnetic spectrum.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_creating) ...[
                              TextFormField(
                                controller: _displayName,
                                style: TextStyle(color: foreground),
                                decoration: _fieldStyle(
                                  theme,
                                  'Display name',
                                  Icons.badge_outlined,
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _username,
                              style: TextStyle(color: foreground),
                              decoration: _fieldStyle(
                                theme,
                                'Email or Username',
                                Icons.person_outline,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Enter your username'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              onFieldSubmitted: (_) => _submit(),
                              style: TextStyle(color: foreground),
                              decoration:
                                  _fieldStyle(
                                    theme,
                                    'Password',
                                    Icons.lock_outline,
                                  ).copyWith(
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: faint,
                                      ),
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                    ),
                                  ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Enter your password'
                                  : null,
                            ),
                            if (!_creating) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _remember,
                                    activeColor: accent,
                                    checkColor: isDark
                                        ? Colors.black
                                        : Colors.white,
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    onChanged: (v) =>
                                        setState(() => _remember = v ?? false),
                                  ),
                                  Flexible(
                                    child: Text(
                                      'Remember me',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      minimumSize: const Size(0, 36),
                                    ),
                                    onPressed: _showPasswordHelp,
                                    child: Text(
                                      'Forgot password?',
                                      style: TextStyle(
                                        color: accent,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            _buildGradientButton(),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: Divider(color: divider)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    'OR',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: faint,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: divider)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: foreground,
                                side: BorderSide(color: accent, width: 1.4),
                                minimumSize: const Size.fromHeight(54),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(30),
                                  ),
                                ),
                              ),
                              onPressed: _busy
                                  ? null
                                  : () =>
                                        setState(() => _creating = !_creating),
                              icon: Icon(
                                _creating
                                    ? Icons.arrow_back
                                    : Icons.person_add_alt,
                              ),
                              label: Text(
                                _creating ? 'BACK TO LOG IN' : 'CREATE ACCOUNT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Learn  ·  Explore  ·  Grow',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: muted,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppConfig.hasSupabase
                            ? 'Cloud mode - use your EMQuest account'
                            : 'Demo - teacher: teacher / quest123\n'
                                  'students: student1...student4 / quest123',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: faint, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleToggle(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final unselected = isDark ? Colors.white : theme.colorScheme.onSurface;

    Widget segment(Role role, IconData icon, String label) {
      final selected = _role == role;
      final color = selected ? Colors.white : unselected;
      return InkWell(
        onTap: () => setState(() => _role = role),
        borderRadius: BorderRadius.circular(30),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF3D5AFE), Color(0xFF7C4DFF)],
                  )
                : null,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.35)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white24 : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(child: segment(Role.student, Icons.school, 'Student Login')),
          const SizedBox(width: 4),
          Expanded(
            child: segment(
              Role.teacher,
              Icons.cast_for_education,
              'Teacher Login',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3D5AFE), Color(0xFF7C4DFF), Color(0xFF40C4FF)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
          ),
        ),
        onPressed: _busy ? null : _submit,
        child: _busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _creating ? Icons.person_add_alt : Icons.lock_open,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _creating ? 'CREATE ACCOUNT' : 'LOG IN',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  InputDecoration _fieldStyle(ThemeData theme, String label, IconData icon) {
    final isDark = theme.brightness == Brightness.dark;
    final faint = isDark ? Colors.white54 : theme.colorScheme.outline;
    final accent = isDark ? _cyan : theme.colorScheme.primary;
    final divider = isDark ? Colors.white24 : theme.colorScheme.outlineVariant;
    final pillBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(30)),
      borderSide: BorderSide(color: divider),
    );

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: faint),
      floatingLabelStyle: TextStyle(color: accent),
      prefixIcon: Icon(icon, color: faint, size: 20),
      filled: true,
      fillColor: isDark
          ? Colors.black.withValues(alpha: 0.35)
          : theme.colorScheme.surfaceContainerLow,
      enabledBorder: pillBorder,
      focusedBorder: pillBorder.copyWith(
        borderSide: BorderSide(color: accent, width: 1.6),
      ),
      errorBorder: pillBorder.copyWith(
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: pillBorder.copyWith(
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }
}
