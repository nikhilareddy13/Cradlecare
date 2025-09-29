import 'package:shared_preferences/shared_preferences.dart';

class UserPreferencesService {
  static const String _rememberMeKey = 'remember_me';
  static const String _userEmailKey = 'user_email';
  static const String _userRoleKey = 'user_role';
  static const String _profileSetupDoneKey = 'profile_setup_done';
  static const String _lastLoginTimeKey = 'last_login_time';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Remember Me functionality
  static Future<void> setRememberMe(bool remember) async {
    await _prefs?.setBool(_rememberMeKey, remember);
  }

  static bool getRememberMe() {
    return _prefs?.getBool(_rememberMeKey) ?? false;
  }

  // User Email
  static Future<void> setUserEmail(String email) async {
    await _prefs?.setString(_userEmailKey, email);
  }

  static String? getUserEmail() {
    return _prefs?.getString(_userEmailKey);
  }

  // User Role
  static Future<void> setUserRole(String role) async {
    await _prefs?.setString(_userRoleKey, role);
  }

  static String? getUserRole() {
    return _prefs?.getString(_userRoleKey);
  }

  // Profile Setup Status
  static Future<void> setProfileSetupDone(bool done) async {
    await _prefs?.setBool(_profileSetupDoneKey, done);
  }

  static bool getProfileSetupDone() {
    return _prefs?.getBool(_profileSetupDoneKey) ?? false;
  }

  // Last Login Time
  static Future<void> setLastLoginTime(DateTime time) async {
    await _prefs?.setInt(_lastLoginTimeKey, time.millisecondsSinceEpoch);
  }

  static DateTime? getLastLoginTime() {
    final timestamp = _prefs?.getInt(_lastLoginTimeKey);
    return timestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : null;
  }

  // Clear all user data (for logout)
  static Future<void> clearUserData() async {
    await _prefs?.remove(_rememberMeKey);
    await _prefs?.remove(_userEmailKey);
    await _prefs?.remove(_userRoleKey);
    await _prefs?.remove(_profileSetupDoneKey);
    await _prefs?.remove(_lastLoginTimeKey);
  }

  // Check if user should be automatically logged in
  static bool shouldAutoLogin() {
    if (!getRememberMe()) return false;

    final lastLogin = getLastLoginTime();
    if (lastLogin == null) return false;

    // Auto-login is valid for 30 days
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return lastLogin.isAfter(thirtyDaysAgo);
  }
}
