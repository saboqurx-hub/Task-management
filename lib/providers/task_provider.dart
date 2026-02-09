import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  Task? _selectedTask;
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  Task? get selectedTask => _selectedTask;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize and load tasks
  Future<void> loadTasks({DateTime? date, String? userId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await ApiService.getTasks(date: date, userId: userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _tasks = [];
      if (kDebugMode) {
        print('Error loading tasks: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Task> getUserTasks(String userId) {
    return _tasks.where((task) => task.userId == userId).toList();
  }

  List<Task> getUpcomingTasks(String userId) {
    final userTasks = getUserTasks(userId);
    final now = DateTime.now();
    return userTasks.where((task) {
      final taskDateTime = DateTime(
        task.date.year,
        task.date.month,
        task.date.day,
      );
      return !task.isCompleted && (taskDateTime.isAfter(now) || 
             (taskDateTime.year == now.year && 
              taskDateTime.month == now.month && 
              taskDateTime.day == now.day));
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  void selectTask(Task task) {
    _selectedTask = task;
    notifyListeners();
  }

  // Load a single task from API
  Future<Task?> loadTaskById(String taskId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final task = await ApiService.getTaskById(taskId);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return task;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error loading task: $e');
      }
      return null;
    }
  }

  Future<bool> addTask(Task task) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdTask = await ApiService.createTask(
        title: task.title,
        date: task.date,
        startTime: task.startTime,
        endTime: task.endTime,
        description: task.description,
        category: task.category,
        userId: task.userId,
        activityType: task.activityType,
      );

      _tasks.add(createdTask);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error adding task: $e');
      }
      return false;
    }
  }

  Future<bool> updateTask(Task updatedTask) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final task = await ApiService.updateTask(
        id: updatedTask.id,
        title: updatedTask.title,
        date: updatedTask.date,
        startTime: updatedTask.startTime,
        endTime: updatedTask.endTime,
        description: updatedTask.description,
        category: updatedTask.category,
        isCompleted: updatedTask.isCompleted,
        activityType: updatedTask.activityType,
      );

      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
      } else {
        _tasks.add(task);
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
        print('Error updating task: $e');
      }
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteTask(taskId);
      _tasks.removeWhere((task) => task.id == taskId);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('Error deleting task: $e');
      }
      return false;
    }
  }

  Future<bool> markTaskAsCompleted(String taskId, bool isCompleted) async {
    final task = getTaskById(taskId);
    if (task == null) return false;

    final updatedTask = task.copyWith(isCompleted: isCompleted);
    return await updateTask(updatedTask);
  }

  Future<bool> rescheduleTask(String taskId, DateTime newDate, String newStartTime, String newEndTime) async {
    final task = getTaskById(taskId);
    if (task == null) return false;

    final updatedTask = task.copyWith(
      date: newDate,
      startTime: newStartTime,
      endTime: newEndTime,
    );
    return await updateTask(updatedTask);
  }

  // Refresh tasks from API
  Future<void> refreshTasks({DateTime? date, String? userId}) async {
    await loadTasks(date: date, userId: userId);
  }
}
