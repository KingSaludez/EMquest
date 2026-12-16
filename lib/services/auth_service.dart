import '../models/models.dart';
import 'store.dart';

/// Mock authentication against the local "online system".
///
/// Simulates network latency so the UI can show a real
/// "Connecting to EMQuest…" state. Replace these methods with
/// HTTP calls when a backend exists.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Account? current;

  Future<void> _simulateNetwork() =>
      Future.delayed(const Duration(milliseconds: 900));

  Future<void> signIn({
    required String username,
    required String password,
    required Role role,
  }) async {
    await _simulateNetwork();

    final account = AppStore.instance.findAccountByUsername(username.trim());
    if (account == null || account.password != password) {
      throw AuthException('Incorrect username or password.');
    }
    if (account.role != role) {
      throw AuthException(
        'That account is a ${role == Role.student ? 'teacher' : 'student'} account. '
        'Switch the tab and try again.',
      );
    }
    current = account;
  }

  Future<void> createAccount({
    required String username,
    required String password,
    required String displayName,
    required Role role,
  }) async {
    await _simulateNetwork();

    final clean = username.trim();
    if (clean.isEmpty || clean.length < 3) {
      throw AuthException('Username must be at least 3 characters.');
    }
    if (password.length < 5) {
      throw AuthException('Password must be at least 5 characters.');
    }
    if (AppStore.instance.findAccountByUsername(clean) != null) {
      throw AuthException('That username is already taken.');
    }

    final account = Account(
      id: AppStore.instance.newId('acc'),
      username: clean,
      password: password,
      displayName: displayName.trim().isEmpty ? clean : displayName.trim(),
      role: role,
    );
    await AppStore.instance.addAccount(account);
    current = account;
  }

  void signOut() => current = null;
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
