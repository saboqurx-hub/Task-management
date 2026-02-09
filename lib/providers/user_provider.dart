import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all users from API
  Future<void> loadUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await ApiService.getAllUsers();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _users = [];
      if (kDebugMode) {
        print('Error loading users: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  // Update user status (activate/deactivate)
  Future<bool> updateUserStatus(String userId, bool isActive) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await ApiService.updateUserStatus(
        userId: userId,
        isActive: isActive,
      );

      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _users[index] = updatedUser;
      }

      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error updating user status: $e');
      }
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteUser(userId);
      _users.removeWhere((user) => user.id == userId);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error deleting user: $e');
      }
      return false;
    }
  }

  // Create user
  Future<bool> createUser({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? username,
    String? address,
    bool isActive = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newUser = await ApiService.createUser(
        name: name,
        email: email,
        password: password,
        phone: phone,
        username: username,
        address: address,
        isActive: isActive,
      );

      _users.insert(0, newUser); // Add at beginning
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error creating user: $e');
      }
      return false;
    }
  }

  // Update user
  Future<bool> updateUser({
    required String userId,
    String? name,
    String? email,
    String? password,
    String? phone,
    String? username,
    String? address,
    bool? isActive,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await ApiService.updateUser(
        userId: userId,
        name: name,
        email: email,
        password: password,
        phone: phone,
        username: username,
        address: address,
        isActive: isActive,
      );

      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _users[index] = updatedUser;
      }

      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error updating user: $e');
      }
      return false;
    }
  }

  // Refresh users from API
  Future<void> refreshUsers() async {
    await loadUsers();
  }

  int get totalUsers => _users.length;
  
  int get activeUsers => _users.where((u) => u.isActive == true).length;
  int get inactiveUsers => _users.where((u) => u.isActive == false).length;
}
