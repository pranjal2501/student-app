import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {

  static const String _userKey = "employee_user";
  static const String _loginKey = "is_logged_in";

  /// Save employee data after login
  static Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_userKey, jsonEncode(userData));
    await prefs.setBool(_loginKey, true);
  }

  /// Check login status
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loginKey) ?? false;
  }

  /// Get stored employee data
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();

    final userString = prefs.getString(_userKey);

    if (userString == null) return null;

    return jsonDecode(userString);
  }

  /// Get employee ID directly
  static Future<String?> getEmployeeId() async {
  final user = await getUser();
  print("Stored User => $user");
  return user?["_id"];
}

  /// Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}