import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static const _keyEmail = 'email';
  static const _keyLoggedIn = 'logged_in';

  static const Map<String, String> _validAccounts = {
    'admin@gmail.com': 'admin',
    'user@gmail.com': 'user',
    '123230227@gmail.com': '123230227',
  };

  static Future<bool> login(String email, String password) async {
    final valid = _validAccounts[email.trim()] == password.trim();
    if (!valid) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email.trim());
    await prefs.setBool(_keyLoggedIn, true);
    return true;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail) ?? '';
  }
}