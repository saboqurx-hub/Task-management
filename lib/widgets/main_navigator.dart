import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';
import '../screens/user/home_screen.dart';
import '../screens/user/calendar_screen.dart';
import '../screens/user/mark_task_screen.dart';
import '../screens/user/reminder_screen.dart';
import '../screens/user/profile_screen.dart';
import 'bottom_nav_bar.dart';

/// Main Navigator using IndexedStack to prevent screen stacking
/// All bottom nav screens are kept in memory but only active one is shown
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    // Initialize screens once - IndexedStack keeps them in memory
    _screens.addAll([
      const HomeScreen(), // Index 0 - Home
      const CalendarScreen(), // Index 1 - Calendar (Calendar icon)
      const MarkTaskScreen(), // Index 2 - Mark Task (Pie chart icon)
      const SizedBox.shrink(), // Index 3 - Placeholder (FAB in center)
      const ReminderScreen(), // Index 4 - Reminders/Notifications (Bell icon)
      const ProfileScreen(), // Index 5 - Profile (Person icon)
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // Use Consumer to only rebuild when navigation index changes
    return Consumer<NavigationProvider>(
      builder: (context, navProvider, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: IndexedStack(
            index: navProvider.currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: const BottomNavBar(),
          floatingActionButton: _floatingActionButton,
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        );
      },
    );
  }

  // Make FAB const to prevent rebuilding
  static final Widget _floatingActionButton = Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF4A69F0),
          Color(0xFF6C8CF0),
        ],
      ),
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF4A69F0).withOpacity(0.4),
          spreadRadius: 2,
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Builder(
      builder: (context) => FloatingActionButton(
        onPressed: () {
          // Navigate to add task screen - this should push on top, not replace
          Navigator.pushNamed(context, '/add-task');
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    ),
  );
}

/// Helper function to go home safely from any screen
void goHome(BuildContext context) {
  // Clear navigation stack and go to home
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const MainNavigator()),
    (route) => false,
  );
  
  // Also update navigation provider if available
  try {
    final navProvider = Provider.of<NavigationProvider>(context, listen: false);
    navProvider.goToHome();
  } catch (e) {
    // NavigationProvider might not be available on some screens
  }
}
