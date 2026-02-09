import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../models/task.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.id;
      if (userId != null) {
        // Load upcoming reminders from backend API
        final taskProvider = Provider.of<TaskProvider>(context, listen: false);
        taskProvider.loadTasks(userId: userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // AppBar Section
        Container(
          color: Colors.white,
          child: SafeArea(
            bottom: false,
            child: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.chevron_left, color: Color(0xFF333333)),
                onPressed: () {
                  // Navigate to Home using IndexedStack - no Navigator.push()
                  final navProvider =
                      Provider.of<NavigationProvider>(context, listen: false);
                  navProvider.goToHome();
                },
              ),
              title: const Text(
                'Reminders',
                style: TextStyle(
                  color: Color(0xFF333333),
                  fontFamily: 'Roboto',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.home, color: Color(0xFF333333)),
                  onPressed: () {
                    // Navigate to Home using IndexedStack - no Navigator.push()
                    final navProvider =
                        Provider.of<NavigationProvider>(context, listen: false);
                    navProvider.goToHome();
                  },
                  tooltip: 'Go Home',
                ),
              ],
            ),
          ),
        ),
        // Body Content
        Expanded(
          child: Container(
            color: const Color(0xFFF8F8FC),
            child: Consumer<TaskProvider>(
              builder: (context, taskProvider, child) {
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                final userId = authProvider.currentUser?.id ?? 'user_1';

                if (taskProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (taskProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Error loading tasks',
                          style: TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _loadTasks,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final upcomingTasks = taskProvider.getUpcomingTasks(userId);

                if (upcomingTasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No upcoming reminders',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: upcomingTasks.length,
                  itemBuilder: (context, index) {
                    final task = upcomingTasks[index];
                    return _buildReminderCard(task);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(Task task) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('h:mm a');

    // Parse time strings
    final startParts = task.startTime.split(':');
    final startHour = int.parse(startParts[0]);
    final startMinute = int.parse(startParts[1]);

    final taskDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      startHour,
      startMinute,
    );

    final isToday = task.date.year == DateTime.now().year &&
        task.date.month == DateTime.now().month &&
        task.date.day == DateTime.now().day;

    final isUpcoming = taskDateTime.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF4A69F0).withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.notifications_active,
            color: Color(0xFF4A69F0),
          ),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
            fontFamily: 'Roboto',
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  isToday ? 'Today' : dateFormat.format(task.date),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  timeFormat.format(taskDateTime),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontFamily: 'Roboto',
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: isUpcoming
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A69F0).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Upcoming',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A69F0),
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            : const SizedBox.shrink(),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/task-details',
            arguments: task.id,
          );
        },
      ),
    );
  }
}
