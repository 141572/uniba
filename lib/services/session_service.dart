import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyUserId = 'user_id';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyNim = 'nim';

  static int? _memUserId = 1;
  static bool _memLoggedIn = false;
  static String? _memNim = '14012300005';

  // Save session
  Future<void> saveSession(int userId, {String? nim}) async {
    _memUserId = userId;
    _memLoggedIn = true;
    if (nim != null) _memNim = nim;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyUserId, userId);
      await prefs.setBool(_keyIsLoggedIn, true);
      if (nim != null) {
        await prefs.setString(_keyNim, nim);
      }
    } catch (_) {}
  }

  // Get user ID
  Future<int?> getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyUserId) ?? _memUserId;
    } catch (_) {
      return _memUserId;
    }
  }

  // Get NIM
  Future<String?> getNim() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyNim) ?? _memNim;
    } catch (_) {
      return _memNim;
    }
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? _memLoggedIn;
    } catch (_) {
      return _memLoggedIn;
    }
  }

  // Clear session (logout)
  Future<void> clearSession() async {
    _memUserId = null;
    _memLoggedIn = false;
    _memNim = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUserId);
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyNim);
    } catch (_) {}
  }
}
