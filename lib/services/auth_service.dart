import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../config/app_config.dart';
import '../models/models.dart';
import 'store.dart';

/// Authentication for EMQuest.
///
/// Without Supabase configuration it uses the local mock system. With
/// Supabase configured it signs in through Supabase Auth and caches the
/// profile locally for the synchronous UI.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Account? current;

  bool get _cloudEnabled => AppConfig.hasSupabase;

  Future<void> _simulateNetwork() =>
      Future.delayed(const Duration(milliseconds: 900));

  static String emailForUsername(String username) {
    final clean = username.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9._-]'),
      '_',
    );
    return '$clean@emquest.local';
  }

  Future<void> signIn({
    required String username,
    required String password,
    required Role role,
  }) async {
    if (_cloudEnabled) {
      await _signInCloud(username: username, password: password, role: role);
      return;
    }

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

  Future<void> _signInCloud({
    required String username,
    required String password,
    required Role role,
  }) async {
    final client = sb.Supabase.instance.client;
    try {
      final response = await client.auth.signInWithPassword(
        email: emailForUsername(username),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw AuthException('Incorrect username or password.');
      }
      final row = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) {
        await client.auth.signOut();
        throw AuthException(
          'Your account profile is missing. Ask your teacher to check it.',
        );
      }
      final account = AppStore.instance.accountFromProfile(
        Map<String, dynamic>.from(row),
      );
      if (account.role != role) {
        await client.auth.signOut();
        throw AuthException(
          'That account is a ${role == Role.student ? 'teacher' : 'student'} account. '
          'Switch the tab and try again.',
        );
      }
      AppStore.instance.currentRole = account.role;
      await AppStore.instance.refreshFromCloud();
      current = AppStore.instance.accounts.firstWhere(
        (a) => a.id == account.id,
        orElse: () => account,
      );
    } on sb.AuthException {
      throw AuthException('Incorrect username or password.');
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException(
        'Could not connect to the EMQuest server. Check your internet connection.',
      );
    }
  }

  Future<void> createAccount({
    required String username,
    required String password,
    required String displayName,
    required Role role,
  }) async {
    if (_cloudEnabled) {
      await _createCloudAccount(
        username: username,
        password: password,
        displayName: displayName,
        role: role,
      );
      return;
    }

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
      progressPoints: 50,
    );
    await AppStore.instance.addAccount(account);
    current = account;
  }

  Future<void> _createCloudAccount({
    required String username,
    required String password,
    required String displayName,
    required Role role,
  }) async {
    final clean = username.trim();
    if (clean.isEmpty || clean.length < 3) {
      throw AuthException('Username must be at least 3 characters.');
    }
    if (password.length < 5) {
      throw AuthException('Password must be at least 5 characters.');
    }

    final client = sb.Supabase.instance.client;
    try {
      final response = await client.auth.signUp(
        email: emailForUsername(clean),
        password: password,
        data: {
          'username': clean,
          'display_name': displayName.trim().isEmpty
              ? clean
              : displayName.trim(),
          'role': role.name,
        },
      );
      if (response.session == null) {
        throw AuthException(
          'Email confirmation is still enabled. Turn it off in Supabase '
          'Authentication settings, then try again.',
        );
      }
      final user = response.user;
      if (user == null) {
        throw AuthException('Could not create the account.');
      }
      await client
          .from('profiles')
          .update({'progress_points': 50})
          .eq('id', user.id);
      final row = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      final account = AppStore.instance.accountFromProfile(
        Map<String, dynamic>.from(row),
      );
      AppStore.instance.currentRole = account.role;
      await AppStore.instance.refreshFromCloud();
      current = AppStore.instance.accounts.firstWhere(
        (a) => a.id == account.id,
        orElse: () => account,
      );
    } on sb.AuthException catch (error) {
      throw AuthException(error.message);
    } on sb.PostgrestException {
      throw AuthException('That username is already taken.');
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException(
        'Could not connect to the EMQuest server. Check your internet connection.',
      );
    }
  }

  void signOut() {
    current = null;
    AppStore.instance.currentRole = null;
    if (_cloudEnabled) {
      sb.Supabase.instance.client.auth.signOut().ignore();
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
