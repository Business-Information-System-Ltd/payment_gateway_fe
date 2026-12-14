
import 'package:shared_preferences/shared_preferences.dart';

class BsPortalAuthStorage {
  static const String _tokenKey = 'portal_auth_token';
  static const String _roleKey = 'portal_user_role';

  Future<void> saveLogin({
    required String token,
    required String role,
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('Authentication token is empty.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token.trim());
    await prefs.setString(
      _roleKey,
      role.trim().toLowerCase(),
    );
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
  }
}
