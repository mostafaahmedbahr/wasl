import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/login/data/models/app_user.dart';

/// A demo account created on this device. Passwords are only kept in demo
/// mode so a locally registered user can sign in again after a restart.
class DemoAccount {
  const DemoAccount({required this.password, required this.user});

  final String password;
  final AppUser user;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'password': password,
    'user': user.toJson(),
  };

  factory DemoAccount.fromJson(Map<String, dynamic> json) => DemoAccount(
    password: json['password'] as String,
    user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
  );
}

/// Local persistence for demo-mode credentials and the active session.
///
/// Firebase Auth already persists its own session, so this is only used when
/// the app runs with `--dart-define=WASL_USE_FIREBASE=false`.
class DemoSessionStorage {
  DemoSessionStorage(this._prefs);

  final SharedPreferences? _prefs;

  static const String _sessionKey = 'wasl.demo.session';
  static const String _accountsKey = 'wasl.demo.accounts';

  static Future<DemoSessionStorage> create() async {
    try {
      // The platform call may never answer in an unconfigured test binding.
      // Persistence is best effort, so do not block startup on it.
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(milliseconds: 800),
      );
      return DemoSessionStorage(prefs);
    } catch (_) {
      return DemoSessionStorage(null);
    }
  }

  AppUser? readSession() {
    final raw = _prefs?.getString(_sessionKey);
    if (raw == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(AppUser user) =>
      _prefs?.setString(_sessionKey, jsonEncode(user.toJson())) ??
      Future.value();

  Future<void> clearSession() => _prefs?.remove(_sessionKey) ?? Future.value();

  Map<String, DemoAccount> readAccounts() {
    final raw = _prefs?.getString(_accountsKey);
    if (raw == null) return <String, DemoAccount>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (email, value) => MapEntry<String, DemoAccount>(
          email,
          DemoAccount.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return <String, DemoAccount>{};
    }
  }

  Future<void> saveAccount({
    required String email,
    required String password,
    required AppUser user,
  }) async {
    final prefs = _prefs;
    if (prefs == null) return;
    final accounts = readAccounts();
    accounts[email] = DemoAccount(password: password, user: user);
    await prefs.setString(
      _accountsKey,
      jsonEncode(
        accounts.map(
          (key, value) => MapEntry<String, dynamic>(key, value.toJson()),
        ),
      ),
    );
  }
}
