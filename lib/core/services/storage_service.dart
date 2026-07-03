import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/auth_user.dart';

// Flutter equivalent of Angular's localStorage usage in AuthService
// Uses device keychain/keystore — safer than SharedPreferences
class StorageService {
  StorageService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyToken = 'auth_token';
  static const _keyUser  = 'current_user';

  // ── Write ──────────────────────────────────────────────────────────────────

  static Future<void> saveUser(AuthUser user) async {
    await Future.wait([
      _storage.write(key: _keyUser,  value: jsonEncode(user.toJson())),
      _storage.write(key: _keyToken, value: user.token),
    ]);
  }

  // ── Read ───────────────────────────────────────────────────────────────────

  static Future<AuthUser?> getUser() async {
    try {
      final data = await _storage.read(key: _keyUser);
      if (data == null || data.isEmpty) return null;
      return AuthUser.fromJson(jsonDecode(data) as Map<String, dynamic>);
    } catch (_) {
      return null; // corrupted data — treat as logged out
    }
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _keyToken);
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  /// Called on logout — equivalent to Angular's localStorage.clear()
  static Future<void> clear() async {
    await _storage.deleteAll();
  }
}
