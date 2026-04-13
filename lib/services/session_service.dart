import 'package:shared_preferences/shared_preferences.dart';
import '../constants/pref_constants.dart';

class SessionService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('SessionService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // Getters
  static String getString(String key, [String defaultValue = '']) {
    return prefs.getString(key) ?? defaultValue;
  }

  // Setters
  static Future<void> setString(String key, String value) async {
    await prefs.setString(key, value);
  }

  // Clear all
  static Future<void> clear() async {
    await prefs.clear();
  }

  // Check if logged in
  static bool isLoggedIn() {
    return getString(PrefConstants.id).isNotEmpty;
  }

  // Get user type
  static String getUserType() {
    return getString(PrefConstants.userType);
  }

  // Save user login data
  static Future<void> saveUserLogin(Map<String, dynamic> userData) async {
    await setString(PrefConstants.userType, userData['userType'] ?? '');
    await setString(PrefConstants.id, userData['id']?.toString() ?? '');
    await setString(PrefConstants.email, userData['email'] ?? '');
    await setString(PrefConstants.name, userData['name'] ?? '');
    await setString(PrefConstants.password, userData['password'] ?? '');
    await setString(PrefConstants.status, userData['status'] ?? '');
    if (userData['userType'] == 'Foreman') {
      await setString(PrefConstants.address, userData['address'] ?? '');
      await setString(PrefConstants.area, userData['area'] ?? '');
      await setString(PrefConstants.city, userData['city'] ?? '');
      await setString(PrefConstants.state, userData['state'] ?? '');
    }
  }

  // Save admin login
  static Future<void> saveAdminLogin() async {
    await setString(PrefConstants.userType, 'Admin');
    await setString(PrefConstants.id, '0');
    await setString(PrefConstants.email, 'admin@gmail.com');
    await setString(PrefConstants.name, 'Admin');
    await setString(PrefConstants.password, 'admin');
  }
}
