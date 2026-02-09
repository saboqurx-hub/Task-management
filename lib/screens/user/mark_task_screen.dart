import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../models/task.dart';

class MarkTaskScreen extends StatefulWidget {
  const MarkTaskScreen({super.key});

  @override
  State<MarkTaskScreen> createState() => _MarkTaskScreenState();
}

class _MarkTaskScreenState extends State<MarkTaskScreen> {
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
                'Mark Task',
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
                // Get user ID from auth provider, fallback to default user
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
                          onPressed: () {
                            taskProvider.loadTasks(userId: userId);
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final updatedTasks = taskProvider.getUserTasks(userId);

                if (updatedTasks.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text(
                        'No tasks found',
                        style: TextStyle(
                          color: Colors.grey,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: updatedTasks.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildTaskItem(
                          context, updatedTasks[index], index + 1),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskItem(BuildContext context, Task task, int taskNumber) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        // Get the latest task state
        final updatedTask = taskProvider.getTaskById(task.id) ?? task;
        final isCompleted = updatedTask.isCompleted;

        return GestureDetector(
          onTap: () async {
            await taskProvider.markTaskAsCompleted(task.id, !isCompleted);
          },
          child: isCompleted
              ? Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4FFF4),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Task label
                      Text(
                        'Task $taskNumber',
                        style: const TextStyle(
                          color: Color(0xFF6CCF8C),
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Separator
                      const Text(
                        '-',
                        style: TextStyle(
                          color: Colors.grey,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Task title with strikethrough
                      Expanded(
                        child: Text(
                          task.title,
                          style: const TextStyle(
                            color: Color(0xFF666666),
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Color(0xFF6CCF8C),
                            decorationThickness: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Check icon
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4A69F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Task label
                      Text(
                        'Task $taskNumber',
                        style: const TextStyle(
                          color: Color(0xFF333333),
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Separator
                      const Text(
                        '-',
                        style: TextStyle(
                          color: Colors.grey,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Task title
                      Expanded(
                        child: Text(
                          task.title,
                          style: const TextStyle(
                            color: Color(0xFF666666),
                            fontFamily: 'Roboto',
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Empty circle icon
                      Icon(
                        Icons.radio_button_unchecked,
                        color: Colors.grey.shade400,
                        size: 24,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
