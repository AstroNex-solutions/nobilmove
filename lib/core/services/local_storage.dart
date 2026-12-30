import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static late SharedPreferences prefs;

  // مفاتيح ثابته لمنع الأخطاء الإملائية
  static const String langKey = 'lang';
  static const String tokenKey = 'token';
  static const String nameKey = 'name';
  static const String userNameKey = 'userName';
  static const String phoneKey = 'phoneNumber';
  static const String userIdKey = 'userId';
  static const String roleKey = 'role';

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  // الحفظ وقراءة البيانات
  static Future<void> setUser({
    required String token,
    required int userId,
    required String name,
    required String userName,
    required String phoneNumber,
    required String role,
  }) async {
    await prefs.setString(tokenKey, token);
    await prefs.setString(nameKey, name);
    await prefs.setString(userNameKey, userName);
    await prefs.setString(phoneKey, phoneNumber);
    await prefs.setInt(userIdKey, userId);
    await prefs.setString(roleKey, role);
  }

  // Getters
  static String? getToken() => prefs.getString(tokenKey);
  static String? getName() => prefs.getString(nameKey);
  static String? getUserName() => prefs.getString(userNameKey);
  static String? getPhoneNumber() => prefs.getString(phoneKey);
  static int? getUserId() => prefs.getInt(userIdKey);
  static String? getRole() => prefs.getString(roleKey);
  static String? getLanguage() => prefs.getString(langKey);

  // Setters / Updates
  static Future<void> updateUserData({required String name, required String userName}) async {
    await prefs.setString(nameKey, name);
    await prefs.setString(userNameKey, userName);
  }

  static Future<void> updateLanguage(String langCode) async {
    await prefs.setString(langKey, langCode);
  }

  static Future<void> clear() async {
    final String? lang = getLanguage();
    await prefs.clear();
    if (lang != null && lang.isNotEmpty) {
      await prefs.setString(langKey, lang);
    }
  }
}