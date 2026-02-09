import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '../models/user_model.dart';

class ApiService {
  // Base URL - Update this to match your XAMPP setup
  // For Android Emulator: http://10.0.2.2/TaskMGS/backend/api
  // For iOS Simulator: http://localhost/TaskMGS/backend/api
  // For physical device: http://YOUR_PC_IP/TaskMGS/backend/api
  // For Windows/Web localhost: http://localhost/TaskMGS/backend/api
  // NOTE: If your backend is in task_api folder, use: http://localhost/task_api/api
  static const String baseUrl = 'http://localhost/TaskMGS/backend/api';

  // Helper method to handle API responses
  static Map<String, dynamic> _handleResponse(http.Response response) {
    // Check if response body is empty
    if (response.body.trim().isEmpty) {
      throw Exception('Empty response received from server');
    }

    // Check Content-Type header to ensure it's JSON
    final contentType = response.headers['content-type'] ?? '';
    if (contentType.isNotEmpty &&
        !contentType.toLowerCase().contains('application/json')) {
      throw Exception(
          'Server returned non-JSON response: $contentType. Response body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    }

    try {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return data;
    } on FormatException catch (e) {
      // Provide better error message for JSON parsing failures
      throw Exception(
          'Failed to parse JSON response. Server may have returned HTML or plain text. Status: ${response.statusCode}. Error: ${e.message}. Response preview: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    } catch (e) {
      throw Exception(
          'Failed to parse response: ${response.statusCode}. Error: $e. Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    }
  }

  // Create a new task
  static Future<Task> createTask({
    required String title,
    required DateTime date,
    required String startTime,
    required String endTime,
    String description = '',
    String category = '',
    String userId = 'user_1',
    String? activityType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks/create.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'title': title,
          'task_date':
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
          'start_time': startTime,
          'end_time': endTime,
          'description': description,
          'category': category,
          'user_id': userId,
          'activity_type': activityType,
        }),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to create task');
      }
    } catch (e) {
      throw Exception('Error creating task: $e');
    }
  }

  // Get list of tasks
  static Future<List<Task>> getTasks({
    DateTime? date,
    String? userId,
  }) async {
    try {
      String url = '$baseUrl/tasks/list.php?';
      List<String> params = [];

      if (userId != null) {
        params.add('user_id=$userId');
      }

      if (date != null) {
        params.add(
            'date=${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}');
      }

      if (params.isNotEmpty) {
        url += params.join('&');
      }

      final response = await http.get(Uri.parse(url));
      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> tasksJson = data['data'];
        return tasksJson.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load tasks');
      }
    } catch (e) {
      throw Exception('Error loading tasks: $e');
    }
  }

  // Get today's tasks
  static Future<List<Task>> getTodayTasks({String? userId}) async {
    try {
      String url = '$baseUrl/tasks/today.php?';

      if (userId != null) {
        url += 'user_id=$userId';
      }

      final response = await http.get(Uri.parse(url));
      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> tasksJson = data['data'];
        return tasksJson.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load today\'s tasks');
      }
    } catch (e) {
      throw Exception('Error loading today\'s tasks: $e');
    }
  }

  // Get a single task by ID
  static Future<Task> getTaskById(String taskId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tasks/get.php?id=$taskId'),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Task not found');
      }
    } catch (e) {
      throw Exception('Error loading task: $e');
    }
  }

  // Update a task
  static Future<Task> updateTask({
    required String id,
    String? title,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? description,
    String? category,
    bool? isCompleted,
    String? activityType,
  }) async {
    try {
      Map<String, dynamic> updateData = {'id': id};

      if (title != null) updateData['title'] = title;
      if (date != null) {
        updateData['task_date'] =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      }
      if (startTime != null) updateData['start_time'] = startTime;
      if (endTime != null) updateData['end_time'] = endTime;
      if (description != null) updateData['description'] = description;
      if (category != null) updateData['category'] = category;
      if (isCompleted != null) updateData['is_completed'] = isCompleted;
      if (activityType != null) updateData['activity_type'] = activityType;

      final response = await http.post(
        Uri.parse('$baseUrl/tasks/update.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updateData),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to update task');
      }
    } catch (e) {
      throw Exception('Error updating task: $e');
    }
  }

  // Delete a task
  static Future<void> deleteTask(String taskId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks/delete.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': taskId}),
      );

      final data = _handleResponse(response);

      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to delete task');
      }
    } catch (e) {
      throw Exception('Error deleting task: $e');
    }
  }

  // Register a new user
  static Future<User> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? username,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'username': username,
          'address': address,
        }),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Unified login for both users and admins
  // Returns the full JSON response from backend: {success, message, data: {token, user: {...}}}
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      final data = _handleResponse(response);

      if (data['success'] == true) {
        // Return the FULL response structure: {success, message, data: {token, user: {id, email, role}}}
        return data;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      // Re-throw with cleaned message
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      throw Exception(errorMessage);
    }
  }

  // Get current user profile (/me)
  static Future<User> getMe({required String userId}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me.php?user_id=$userId'),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      throw Exception('Error getting user profile: $e');
    }
  }

  // Get upcoming reminders
  static Future<List<Map<String, dynamic>>> getUpcomingReminders(
      {required String userId}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reminders/upcoming.php?user_id=$userId'),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> remindersJson = data['data'];
        return remindersJson
            .map((json) => json as Map<String, dynamic>)
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load reminders');
      }
    } catch (e) {
      throw Exception('Error loading reminders: $e');
    }
  }

  // ========== ADMIN APIs ==========

  // Admin Login
  static Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      const url = '$baseUrl/auth/admin_login.php';
      final body = json.encode({
        'email': email,
        'password': password,
      });

      print('Admin Login - URL: $url');
      print('Admin Login - Request body: $body');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Admin Login - Status code: ${response.statusCode}');
      print('Admin Login - Response body: ${response.body}');

      final data = _handleResponse(response);

      // Check if login was successful
      if (data['success'] == true) {
        // Return data if available, otherwise return the full response
        if (data['data'] != null) {
          return data['data'] as Map<String, dynamic>;
        } else {
          // If no data field, but success is true, return empty map (shouldn't happen)
          return {};
        }
      } else {
        // Login failed - throw exception with the error message
        final errorMessage = data['message'] ?? 'Invalid email or password';
        print('Admin Login - Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      // Re-throw the exception with cleaned message
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      print('Admin Login - Exception: $errorMessage');
      throw Exception(errorMessage);
    }
  }

  // Get Admin Dashboard Stats
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/admin/dashboard_stats.php'));
      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to load stats');
      }
    } catch (e) {
      throw Exception('Error loading admin stats: $e');
    }
  }

  // Get All Users (Admin)
  static Future<List<User>> getAllUsers() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/admin/users_list.php'));
      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> usersJson = data['data'];
        return usersJson.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load users');
      }
    } catch (e) {
      throw Exception('Error loading users: $e');
    }
  }

  // Update User Status (Activate/Deactivate)
  static Future<User> updateUserStatus({
    required String userId,
    required bool isActive,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin/user_update_status.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': int.parse(userId),
          'is_active': isActive ? 1 : 0,
        }),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to update user status');
      }
    } catch (e) {
      throw Exception('Error updating user status: $e');
    }
  }

  // Delete User (Admin)
  static Future<void> deleteUser(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin/user_delete.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': int.parse(userId)}),
      );

      final data = _handleResponse(response);

      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to delete user');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  // Get All Tasks (Admin)
  static Future<List<Task>> getAllTasks(
      {String? userId, bool? isCompleted}) async {
    try {
      String url = '$baseUrl/admin/tasks_list.php?';

      if (userId != null) {
        url += 'user_id=$userId&';
      }

      if (isCompleted != null) {
        url += 'is_completed=${isCompleted ? 1 : 0}';
      }

      final response = await http.get(Uri.parse(url));
      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> tasksJson = data['data'];
        return tasksJson.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load tasks');
      }
    } catch (e) {
      throw Exception('Error loading tasks: $e');
    }
  }

  // Assign Task to User (Admin)
  static Future<Task> assignTask({
    required String taskId,
    required String userId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin/task_assign.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'task_id': int.parse(taskId),
          'user_id': int.parse(userId),
        }),
      );

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return Task.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to assign task');
      }
    } catch (e) {
      throw Exception('Error assigning task: $e');
    }
  }

  // Create User (Admin)
  static Future<User> createUser({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? username,
    String? address,
    bool isActive = true,
  }) async {
    try {
      final url = '$baseUrl/admin/user_create.php';
      final body = json.encode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'username': username,
        'address': address,
        'is_active': isActive ? 1 : 0,
      });

      if (kDebugMode) {
        print('Create User - URL: $url');
        print('Create User - Body: $body');
      }

      final response = await http
          .post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception(
              'Request timeout. Check if server is running and URL is correct.');
        },
      );

      if (kDebugMode) {
        print('Create User - Status: ${response.statusCode}');
        print('Create User - Response: ${response.body}');
      }

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to create user');
      }
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('Failed to fetch') ||
          errorMsg.contains('ClientException')) {
        throw Exception(
            'Cannot connect to server. Please check:\n1. XAMPP Apache is running\n2. Backend URL is correct: $baseUrl\n3. Files are in correct location');
      }
      throw Exception(
          'Error creating user: ${e.toString().replaceFirst('Exception: ', '')}');
    }
  }

  // Update User (Admin)
  static Future<User> updateUser({
    required String userId,
    String? name,
    String? email,
    String? password,
    String? phone,
    String? username,
    String? address,
    bool? isActive,
  }) async {
    try {
      Map<String, dynamic> updateData = {'user_id': int.parse(userId)};

      if (name != null) updateData['name'] = name;
      if (email != null) updateData['email'] = email;
      if (password != null) updateData['password'] = password;
      if (phone != null) updateData['phone'] = phone;
      if (username != null) updateData['username'] = username;
      if (address != null) updateData['address'] = address;
      if (isActive != null) updateData['is_active'] = isActive ? 1 : 0;

      final url = '$baseUrl/admin/user_update.php';
      final body = json.encode(updateData);

      if (kDebugMode) {
        print('Update User - URL: $url');
        print('Update User - Body: $body');
      }

      final response = await http
          .post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception(
              'Request timeout. Check if server is running and URL is correct.');
        },
      );

      if (kDebugMode) {
        print('Update User - Status: ${response.statusCode}');
        print('Update User - Response: ${response.body}');
      }

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return User.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to update user');
      }
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('Failed to fetch') ||
          errorMsg.contains('ClientException')) {
        throw Exception(
            'Cannot connect to server. Please check:\n1. XAMPP Apache is running\n2. Backend URL is correct: $baseUrl\n3. Files are in correct location');
      }
      throw Exception(
          'Error updating user: ${e.toString().replaceFirst('Exception: ', '')}');
    }
  }

  // Get report data for PDF export
  static Future<Map<String, dynamic>> getReportData({
    String? startDate,
    String? endDate,
    String? category,
    bool? isCompleted,
    String? userId,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (category != null) queryParams['category'] = category;
      if (isCompleted != null)
        queryParams['is_completed'] = isCompleted ? '1' : '0';
      if (userId != null) queryParams['user_id'] = userId;

      final uri = Uri.parse('$baseUrl/admin/reports_export_pdf.php')
          .replace(queryParameters: queryParams);

      final response = await http.get(uri);

      final data = _handleResponse(response);

      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to get report data');
      }
    } catch (e) {
      throw Exception(
          'Error getting report data: ${e.toString().replaceFirst('Exception: ', '')}');
    }
  }
}
