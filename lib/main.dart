import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'providers/user_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/navigation_provider.dart';
import 'screens/user/onboarding_screen.dart';
import 'screens/user/login_screen.dart';
import 'screens/user/register_screen.dart';
import 'screens/user/forgot_password_screen.dart';
import 'screens/user/home_screen.dart';
import 'screens/user/task_details_screen.dart';
import 'screens/user/add_task_screen.dart';
import 'screens/user/reschedule_task_screen.dart';
import 'screens/user/mark_task_screen.dart';
import 'screens/user/calendar_screen.dart';
import 'screens/user/profile_screen.dart';
import 'screens/user/account_screen.dart';
import 'screens/user/sync_success_screen.dart';
import 'models/task.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/admin_tasks_screen.dart';
import 'screens/admin/admin_reports_screen.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/main_navigator.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Task Management System',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/onboarding',
            routes: {
              '/onboarding': (context) => const OnboardingScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/home': (context) => const MainNavigator(),
              '/task-details': (context) {
                final taskId = ModalRoute.of(context)!.settings.arguments as String;
                return Scaffold(
                  body: TaskDetailsScreen(taskId: taskId),
                  appBar: AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacementNamed('/home');
                        }
                      },
                    ),
                    backgroundColor: Colors.white,
                    elevation: 0,
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.home, color: Color(0xFF333333)),
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (context) => const MainNavigator()),
                            (route) => false,
                          );
                        },
                        tooltip: 'Go Home',
                      ),
                    ],
                  ),
                );
              },
              '/add-task': (context) => const AddTaskScreen(),
              '/edit-task': (context) {
                final task = ModalRoute.of(context)!.settings.arguments as Task?;
                return AddTaskScreen(task: task);
              },
              '/reschedule-task': (context) {
                final taskId = ModalRoute.of(context)!.settings.arguments as String;
                return RescheduleTaskScreen(taskId: taskId);
              },
              '/mark-task': (context) => const MainNavigator(),
              // Removed /calendar route - use MainNavigator with IndexedStack instead
              '/profile': (context) => const MainNavigator(),
              '/account': (context) => const AccountScreen(),
              '/sync-success': (context) => SyncSuccessScreen(
                autoCloseDelay: const Duration(seconds: 2),
              ),
              '/admin-login': (context) => const AdminLoginScreen(),
              '/admin-dashboard': (context) => const AdminDashboardScreen(),
              '/admin-users': (context) => const AdminUsersScreen(),
              '/admin-tasks': (context) => const AdminTasksScreen(),
              '/admin-reports': (context) => const AdminReportsScreen(),
            },
          );
        },
      ),
    );
  }
}

class HomeScreenWrapper extends StatelessWidget {
  const HomeScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: const HomeScreen(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      floatingActionButton: Container(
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
        child: FloatingActionButton(
          onPressed: () {
            // UI only - no logic
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class MarkTaskScreenWrapper extends StatelessWidget {
  const MarkTaskScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      body: const MarkTaskScreen(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      floatingActionButton: Container(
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
        child: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, '/add-task');
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class CalendarScreenWrapper extends StatelessWidget {
  const CalendarScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const CalendarScreen(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // UI only - no logic
        },
        backgroundColor: const Color(0xFF6C8CF0),
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class ProfileScreenWrapper extends StatelessWidget {
  const ProfileScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: const ProfileScreen(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
      floatingActionButton: Container(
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
        child: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, '/add-task');
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class TaskDetailsScreenWrapper extends StatelessWidget {
  final String taskId;

  const TaskDetailsScreenWrapper({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TaskDetailsScreen(taskId: taskId),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // UI only - no logic
        },
        backgroundColor: const Color(0xFF6C8CF0),
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
