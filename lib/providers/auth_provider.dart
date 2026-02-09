import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  static const String _userKey = 'current_user';
  static const String _loginStatusKey = 'is_logged_in';
  static const String _adminStatusKey = 'is_admin';

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;

  AuthProvider() {
    _loadUserSession();
  }

  // Load user session from SharedPreferences
  Future<void> _loadUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_loginStatusKey) ?? false;
      final isAdmin = prefs.getBool(_adminStatusKey) ?? false;

      if (isLoggedIn) {
        final userJson = prefs.getString(_userKey);
        if (userJson != null) {
          final userMap = json.decode(userJson) as Map<String, dynamic>;
          _currentUser = User.fromJson(userMap);
          _isLoggedIn = true;
          _isAdmin = isAdmin;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error loading user session: $e');
    }
  }

  // Save user session to SharedPreferences
  Future<void> _saveUserSession(User user, bool isAdmin) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, json.encode(user.toJson()));
      await prefs.setBool(_loginStatusKey, true);
      await prefs.setBool(_adminStatusKey, isAdmin);
    } catch (e) {
      debugPrint('Error saving user session: $e');
    }
  }

  // Clear user session from SharedPreferences
  Future<void> _clearUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_loginStatusKey);
      await prefs.remove(_adminStatusKey);
    } catch (e) {
      debugPrint('Error clearing user session: $e');
    }
  }

  // Unified login for both users and admins
  // Returns the FULL response structure: {success, message, data: {token, user: {id, email, role}}}
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Call unified login endpoint
      // Backend uses sendJSONResponse which wraps data in 'data' field
      // Expected response: {success: true, message: "...", data: {token: "...", user: {id, email, role}}}
      final fullResponse =
          await ApiService.login(email: email, password: password);

      // Verify response has 'success' field
      if (fullResponse['success'] != true) {
        throw Exception(fullResponse['message'] ?? 'Login failed');
      }

      // Extract user data from response
      // Expected structure: {success, message, data: {token, user: {...}}}
      // Fallback: {success, message, data: {id, name, email, ...}} (old structure)
      final dataField = fullResponse['data'];
      if (dataField == null || dataField is! Map<String, dynamic>) {
        debugPrint(
            'Login response error: data field missing or invalid. Response: $fullResponse');
        throw Exception(
            'Invalid response structure: data field is missing or invalid');
      }

      Map<String, dynamic> userData;

      // Check if data has 'user' key (new structure: data: {token, user: {...}})
      if (dataField.containsKey('user') &&
          dataField['user'] is Map<String, dynamic>) {
        userData = dataField['user'] as Map<String, dynamic>;
      }
      // Fallback: data contains user fields directly (old structure: data: {id, name, email, ...})
      else if (dataField.containsKey('id') || dataField.containsKey('email')) {
        // Old structure - data field IS the user data
        userData = dataField;
        debugPrint('Using fallback: data field contains user data directly');
      } else {
        debugPrint(
            'Login response error: user field missing or invalid. Data keys: ${dataField.keys.toList()}');
        throw Exception(
            'Invalid response structure: user field is missing or invalid');
      }

      // Extract role from user data - works for both admin and user
      // If role is not in userData, try to determine from email/username (fallback)
      String role = (userData['role']?.toString() ?? '').toLowerCase();
      if (role.isEmpty) {
        // Fallback: determine role from email or username
        final email = (userData['email']?.toString() ?? '').toLowerCase();
        final username = (userData['username']?.toString() ?? '').toLowerCase();
        if (email == 'admin@taskmgs.com' || username == 'admin') {
          role = 'admin';
        } else {
          role = 'user';
        }
      }
      final isAdmin = role == 'admin';

      // Create User object from user data (works for both admin and user)
      _currentUser = User(
        id: (userData['id'] ?? '').toString(),
        name: userData['name'] ?? '',
        email: userData['email'] ?? email,
        phoneNumber: userData['phoneNumber'],
        username: userData['username'],
        address: userData['address'],
      );

      _isLoggedIn = true;
      _isAdmin = isAdmin;

      // Save session with role information
      await _saveUserSession(_currentUser!, isAdmin);
      notifyListeners();

      // Return the FULL response structure: {success, message, data: {token, user: {...}}}
      return fullResponse;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  // Deprecated: Use login() instead. Kept for backward compatibility.
  Future<bool> loginUser(String email, String password) async {
    try {
      final result = await login(email, password);
      return result['success'] == true && result['role'] == 'user';
    } catch (e) {
      rethrow;
    }
  }

  // Register user with API
  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    String? phoneNumber,
    String? address,
  }) async {
    try {
      final user = await ApiService.register(
        name: name,
        email: email,
        password: password,
        phone: phoneNumber,
        address: address,
      );

      _currentUser = user;
      _isLoggedIn = true;
      _isAdmin = false;

      await _saveUserSession(user, false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      rethrow;
    }
  }

  // Admin login via API
  Future<bool> loginAdmin(String email, String password) async {
    try {
      final adminData =
          await ApiService.adminLogin(email: email, password: password);

      // Handle both 'id' and 'admin_id' fields for compatibility
      final adminId = adminData['admin_id'] ?? adminData['id'] ?? 'admin';

      _currentUser = User(
        id: adminId.toString(),
        name: adminData['name'] ?? 'Admin',
        email: adminData['email'] ?? email,
      );
      _isLoggedIn = true;
      _isAdmin = true;

      await _saveUserSession(_currentUser!, true);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Admin login error: $e');
      rethrow;
    }
  }

  // Logout user
  void logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    _isAdmin = false;
    await _clearUserSession();
    notifyListeners();
  }

  // Reset password (placeholder for now)
  Future<bool> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // TODO: Implement password reset API
    return true;
  }
}
