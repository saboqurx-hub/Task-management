import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';
import '../../widgets/main_navigator.dart';
import 'add_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  Task? _loadedTask;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    // First try to get from local cache
    Task? task = taskProvider.getTaskById(widget.taskId);
    
    if (task == null) {
      // If not found locally, load from API
      setState(() {
        _isLoading = true;
        _error = null;
      });
      
      task = await taskProvider.loadTaskById(widget.taskId);
      
      setState(() {
        _isLoading = false;
        if (task == null) {
          _error = 'Task not found';
        } else {
          _loadedTask = task;
        }
      });
    } else {
      setState(() {
        _loadedTask = task;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Task Details',
            style: TextStyle(
              color: Color(0xFF333333),
              fontFamily: 'Roboto',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _loadedTask == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Task Details',
            style: TextStyle(
              color: Color(0xFF333333),
              fontFamily: 'Roboto',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error ?? 'Task not found',
                style: const TextStyle(
                  color: Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _loadTask();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final task = taskProvider.getTaskById(widget.taskId) ?? _loadedTask!;

        final dateFormat = DateFormat('dd/M/yyyy');
        final timeFormat = DateFormat('h:mm a');
        
        // Parse time strings safely
        String timeString = '';
        String dateString = '';
        
        try {
          final startParts = task.startTime.split(':');
          final endParts = task.endTime.split(':');
          if (startParts.length >= 2 && endParts.length >= 2) {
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
            
            timeString = '${timeFormat.format(startDateTime)} - ${timeFormat.format(endDateTime)}';
          } else {
            timeString = '${task.startTime} - ${task.endTime}';
          }
        } catch (e) {
          timeString = '${task.startTime} - ${task.endTime}';
        }
        
        try {
          dateString = dateFormat.format(task.date);
        } catch (e) {
          dateString = 'Invalid date';
        }

        return Column(
          children: [
            // AppBar Section
            Container(
              color: Colors.white,
              child: SafeArea(
                bottom: false,
                child: AppBar(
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
                  title: const Text(
                    'Task Details',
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
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const MainNavigator()),
                          (route) => false,
                        );
                      },
                      tooltip: 'Go Home',
                    ),
                  ],
                ),
              ),
            ),
            // Body Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task Summary Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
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
                          // Task Title
                          Text(
                            task.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                              fontFamily: 'Roboto',
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Category and Details row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                task.activityType ?? 'Punctuated Activity',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                              const Text(
                                'Details',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF666666),
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Time row
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeString,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Date row
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                dateString,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Reschedule button (aligned right)
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddTaskScreen(task: task),
                                  ),
                                ).then((_) {
                                  // Refresh the screen when returning from edit
                                  setState(() {});
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4A69F0),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Reschedule',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Details Section Header
                    const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                        fontFamily: 'Roboto',
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Description text
                    Text(
                      task.description.isNotEmpty
                          ? task.description
                          : 'No description available.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'Roboto',
                        height: 1.5,
                      ),
                    ),
                    // Space so content doesn't hide behind nav + FAB
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
