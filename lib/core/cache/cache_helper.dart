import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CacheHelper {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _keyToken = 'token';
  static const String _keyRole = 'role';

  // ---------- Token ----------

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ---------- Role ----------

  static Future<void> saveRole(String role) async {
    await _storage.write(key: _keyRole, value: role.toLowerCase());
  }

  /// Lowercase role ('student' / 'teacher'), or null if not saved.
  static Future<String?> getRole() async {
    return await _storage.read(key: _keyRole);
  }

  // ---------- Clear ----------

  /// Clears the whole session (token + role).
  static Future<void> clearToken() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyRole);
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
