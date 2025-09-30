import 'package:shared_preferences/shared_preferences.dart';

class PrefsAuth {
  static const _KUser = 'Username';
  static const _KPass = 'Password';
  static const _KLogged = 'LoggedIn';

  static Future<bool> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_KUser)) return false;
    await prefs.setString(_KUser, username);
    await prefs.setString(_KPass, password);
    await prefs.setBool(_KLogged, true);
    return true;
  }

  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString(_KUser);
    final savedPass = prefs.getString(_KPass);
    if (username == savedUser && password == savedPass) {
      await prefs.setBool(_KLogged, true);
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_KLogged, false);
  }

  static Future<void> wipe() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_KLogged) ?? false;
  }

  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_KUser);
  }
}
