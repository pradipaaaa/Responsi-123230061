import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static const _loggedInKey = 'is_logged_in';
  static const _usernameKey = 'logged_username';

  Future<String?> getLoggedUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_loggedInKey) ?? false;
    final username = prefs.getString(_usernameKey);

    if (!isLoggedIn || username == null || username.isEmpty) return null;
    return username;
  }

  Future<void> saveLogin(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, true);
    await prefs.setString(_usernameKey, username);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, false);
  }
}
