import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/navigation_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _userName = 'User'; // Default name, will be updated from backend
  String _searchQuery = ''; // Search query for filtering tasks

  @override
  void initState() {
    super.initState();
    // Load user profile and tasks when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserProfile();
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;
      if (userId != null) {
        taskProvider.loadTasks(userId: userId);
      }
    });

    // Listen to search controller changes
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  Future<void> _loadUserProfile() async {
    // Use cached user name from auth provider - login already returns name
    // Do not block on /me API call to prevent freezes
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (mounted && authProvider.currentUser != null) {
      setState(() {
        _userName = authProvider.currentUser!.name.isNotEmpty
            ? authProvider.currentUser!.name
            : 'User';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final currentDate = dateFormat.format(DateTime.now()).toUpperCase();
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A1A1A),
                  Color(0xFF0F0F0F),
                  Color(0xFF000000),
                ],
              )
            : null,
        color: isDark
            ? null
            : const Color(0xFFF8F8FC), // Light grey background like screenshot
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top header with menu and moon icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.menu,
                      color: isDark ? Colors.white : const Color(0xFF333333),
                    ),
                    onPressed: () {
                      _showMenuDrawer(context);
                    },
                  ),
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return IconButton(
                        icon: Icon(
                          themeProvider.isDarkMode
                              ? Icons.light_mode
                              : Icons.dark_mode,
                          color:
                              isDark ? Colors.white : const Color(0xFF333333),
                        ),
                        onPressed: () {
                          themeProvider.toggleTheme();
                        },
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Greeting
              Text(
                'Hello $_userName',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),

              const SizedBox(height: 4),

              // Date
              Text(
                currentDate,
                style: TextStyle(
                  fontSize: 14,
                  color:
                      isDark ? Colors.grey.shade400 : const Color(0xFF666666),
                  fontFamily: 'Roboto',
                ),
              ),

              const SizedBox(height: 24),

              // Search Bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Find task',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                  suffixIcon: Icon(
                    Icons.search,
                    color: isDark ? Colors.white : const Color(0xFF333333),
                  ),
                ),
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),

              const SizedBox(height: 32),

              // Next Tasks Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Next Tasks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF333333),
                      fontFamily: 'Roboto',
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? Colors.grey.shade400
                            : const Color(0xFF4A69F0),
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Task Cards
              Consumer<TaskProvider>(
                builder: (context, taskProvider, child) {
                  final authProvider =
                      Provider.of<AuthProvider>(context, listen: false);
                  final userId = authProvider.currentUser?.id ?? 'user_1';

                  if (taskProvider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (taskProvider.error != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            const Text(
                              'Error loading tasks',
                              style: TextStyle(
                                color: Colors.red,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                taskProvider.loadTasks(userId: userId);
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  var upcomingTasks = taskProvider.getUpcomingTasks(userId);

                  // Filter tasks based on search query
                  if (_searchQuery.isNotEmpty) {
                    upcomingTasks = upcomingTasks.where((task) {
                      return task.title.toLowerCase().contains(_searchQuery) ||
                          (task.activityType
                                  ?.toLowerCase()
                                  .contains(_searchQuery) ??
                              false) ||
                          task.description.toLowerCase().contains(_searchQuery);
                    }).toList();
                  }

                  // Take first 3 for display
                  final displayTasks = upcomingTasks.take(3).toList();

                  if (displayTasks.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'No upcoming tasks',
                          style: TextStyle(
                            color: isDark ? Colors.grey.shade400 : Colors.grey,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ),
                    );
                  }

                  // Use ListView.builder for better performance with many items
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayTasks.length,
                    itemBuilder: (context, index) {
                      final task = displayTasks[index];
                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: index < displayTasks.length - 1 ? 14 : 0),
                        child: _buildTaskCard(context, task),
                      );
                    },
                  );
                },
              ),

              // IMPORTANT: space so content doesn't hide behind nav + FAB
              const SizedBox(height: 110),
            ],
          ),
        ),
      ),
    );
  }

  void _showMenuDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildDrawer(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF4A69F0),
                    child: Text(
                      _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : const Color(0xFF333333),
                          ),
                        ),
                        if (authProvider.currentUser?.email != null)
                          Text(
                            authProvider.currentUser!.email,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Menu Items
            ListTile(
              leading: Icon(
                Icons.person,
                color: isDark ? Colors.white : const Color(0xFF333333),
              ),
              title: Text(
                'Profile',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF333333),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                final navProvider =
                    Provider.of<NavigationProvider>(context, listen: false);
                navProvider.goToProfile();
              },
            ),
            ListTile(
              leading: Icon(
                Icons.settings,
                color: isDark ? Colors.white : const Color(0xFF333333),
              ),
              title: Text(
                'Settings',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF333333),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                final navProvider =
                    Provider.of<NavigationProvider>(context, listen: false);
                navProvider.goToProfile();
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.logout,
                color: Colors.red.shade600,
              ),
              title: Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red.shade600,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Logout',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirmed == true && mounted) {
                  authProvider.logout();
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, task) {
    final dateFormat = DateFormat('dd/M/yyyy');
    final timeFormat = DateFormat('h:mm a');

    // Parse time strings
    final startParts = task.startTime.split(':');
    final endParts = task.endTime.split(':');
    final startHour = int.parse(startParts[0]);
    final startMinute = int.parse(startParts[1]);
    final endHour = int.parse(endParts[0]);
    final endMinute = int.parse(endParts[1]);

    final startDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      startHour,
      startMinute,
    );
    final endDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      endHour,
      endMinute,
    );

    final timeString =
        '${timeFormat.format(startDateTime)} - ${timeFormat.format(endDateTime)}';
    final dateString = dateFormat.format(task.date);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Title + Details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                        fontFamily: 'Roboto',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.activityType ?? 'Punctuated Activity',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/task-details',
                    arguments: task.id,
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Details',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Time
          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 16,
                color: Color(0xFF666666),
              ),
              const SizedBox(width: 8),
              Text(
                timeString,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Date
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF666666),
              ),
              const SizedBox(width: 8),
              Text(
                dateString,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Reschedule button (bottom-right) - Blue filled button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/reschedule-task',
                  arguments: task.id,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A69F0),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Reschedule',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
