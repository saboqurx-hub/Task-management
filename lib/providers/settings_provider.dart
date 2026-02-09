import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _profileImageKey = 'profile_image_path';
  static const String _languageKey = 'selected_language';
  static const String _touchAuthKey = 'touch_auth_method';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userPhoneKey = 'user_phone';

  String? _profileImagePath;
  String _selectedLanguage = 'English';
  String? _touchAuthMethod;
  String? _userName;
  String? _userEmail;
  String? _userPhone;

  String? get profileImagePath => _profileImagePath;
  String get selectedLanguage => _selectedLanguage;
  String? get touchAuthMethod => _touchAuthMethod;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _profileImagePath = prefs.getString(_profileImageKey);
      _selectedLanguage = prefs.getString(_languageKey) ?? 'English';
      _touchAuthMethod = prefs.getString(_touchAuthKey);
      _userName = prefs.getString(_userNameKey);
      _userEmail = prefs.getString(_userEmailKey);
      _userPhone = prefs.getString(_userPhoneKey);
      notifyListeners();
    } catch (e) {
      // If loading fails, use defaults
    }
  }

  Future<void> setProfileImage(String? imagePath) async {
    _profileImagePath = imagePath;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (imagePath != null) {
        await prefs.setString(_profileImageKey, imagePath);
      } else {
        await prefs.remove(_profileImageKey);
      }
    } catch (e) {
      // If saving fails, continue without persistence
    }
  }

  Future<void> setLanguage(String language) async {
    _selectedLanguage = language;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, language);
    } catch (e) {
      // If saving fails, continue without persistence
    }
  }

  Future<void> setTouchAuthMethod(String? method) async {
    _touchAuthMethod = method;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (method != null) {
        await prefs.setString(_touchAuthKey, method);
      } else {
        await prefs.remove(_touchAuthKey);
      }
    } catch (e) {
      // If saving fails, continue without persistence
    }
  }

  Future<void> updateUserInfo({
    String? name,
    String? email,
    String? phone,
  }) async {
    if (name != null) _userName = name;
    if (email != null) _userEmail = email;
    if (phone != null) _userPhone = phone;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (name != null) {
        await prefs.setString(_userNameKey, name);
      }
      if (email != null) {
        await prefs.setString(_userEmailKey, email);
      }
      if (phone != null) {
        await prefs.setString(_userPhoneKey, phone);
      }
    } catch (e) {
      // If saving fails, continue without persistence
    }
  }
}
