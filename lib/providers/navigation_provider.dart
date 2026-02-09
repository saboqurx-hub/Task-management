import 'package:flutter/foundation.dart';

class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  // Navigation methods
  void goToHome() {
    _currentIndex = 0; // Home uses index 0
    notifyListeners();
  }

  void goToCalendar() {
    _currentIndex = 1; // Calendar uses index 1
    notifyListeners();
  }

  void goToMarkTask() {
    _currentIndex = 2; // Mark Task uses index 2
    notifyListeners();
  }

  void goToReminders() {
    _currentIndex = 4; // Reminders uses index 4
    notifyListeners();
  }

  void goToProfile() {
    _currentIndex = 5; // Profile uses index 5
    notifyListeners();
  }
}
