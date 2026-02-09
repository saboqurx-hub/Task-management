import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/task.dart';
import '../../data/dummy_data.dart';
import '../../widgets/main_navigator.dart';
import 'task_success_screen.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late DateTime _selectedDate;
  late String _startTime;
  late String _endTime;
  late TextEditingController _descriptionController;
  String? _selectedCategory;
  final List<String> _availableCategories = List.from(taskCategories);

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _titleController = TextEditingController(text: task.title);
      _selectedDate = task.date;
      _startTime = task.startTime;
      _endTime = task.endTime;
      _descriptionController = TextEditingController(text: task.description);
      _selectedCategory = task.category;
    } else {
      _titleController = TextEditingController();
      _selectedDate = DateTime.now();
      _startTime = '14:00';
      _endTime = '16:00';
      _descriptionController = TextEditingController();
      _selectedCategory = null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final timeParts = _startTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      setState(() {
        _startTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _selectEndTime() async {
    final timeParts = _endTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      setState(() {
        _endTime =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _addCustomCategory() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Category'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: 'Enter category name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                setState(() {
                  _availableCategories.add(textController.text.trim());
                  _selectedCategory = textController.text.trim();
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final index = taskCategories.indexOf(category);
    if (index == -1) {
      // Custom category - use default color
      return const Color(0xFFE1BEE7);
    }
    final colors = [
      const Color(0xFFE1BEE7), // Faculty - light purple
      const Color(0xFFF8BBD0), // Work - light pink
      const Color(0xFFC8E6C9), // Designer - light green
      const Color(0xFFF8BBD0), // Backend - light pink
      const Color(0xFFC8E6C9), // UI/UX - light green
      const Color(0xFFFFF9C4), // Design - light yellow
      const Color(0xFFB2DFDB), // Library - light teal
      Colors.grey.shade300, // Course - light gray
      const Color(0xFFB2DFDB), // Frontend - light teal
    ];
    return colors[index % colors.length];
  }

  Color _getCategoryTextColor(String category) {
    final index = taskCategories.indexOf(category);
    if (index == -1) {
      return const Color(0xFF333333);
    }
    final colors = [
      const Color(0xFF7E57C2), // Faculty - purple
      const Color(0xFF333333), // Work - dark grey
      const Color(0xFF333333), // Designer - dark grey
      const Color(0xFF333333), // Backend - dark grey
      const Color(0xFF333333), // UI/UX - dark grey
      const Color(0xFF333333), // Design - dark grey
      const Color(0xFF333333), // Library - dark grey
      const Color(0xFF333333), // Course - dark grey
      const Color(0xFF333333), // Frontend - dark grey
    ];
    return colors[index % colors.length];
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a category'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final currentUser = authProvider.currentUser;

      if (currentUser != null) {
        final task = Task(
          id: widget.task?.id ??
              'task_${DateTime.now().millisecondsSinceEpoch}',
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          date: _selectedDate,
          startTime: _startTime,
          endTime: _endTime,
          category: _selectedCategory!,
          userId: currentUser.id,
          activityType: widget.task?.activityType,
        );

        bool success;
        if (widget.task != null) {
          success = await taskProvider.updateTask(task);
        } else {
          success = await taskProvider.addTask(task);
        }

        if (success && mounted) {
          // Refresh tasks list
          final authProvider =
              Provider.of<AuthProvider>(context, listen: false);
          final userId = authProvider.currentUser?.id ?? 'user_1';
          await taskProvider.refreshTasks(userId: userId);

          if (!mounted) return;

          // Navigate back to home - pop until home or pop current route
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushReplacementNamed('/home');
          }

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.task != null
                  ? 'Task updated successfully'
                  : 'Task created successfully'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (mounted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(taskProvider.error ?? 'Failed to save task'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to create tasks'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMMM dd, yyyy.');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xFF333333)),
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
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const Text(
                  'Title',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                      fontFamily: 'Roboto',
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter task title',
                      hintStyle: TextStyle(
                        color: Color(0xFF999999),
                        fontFamily: 'Roboto',
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 24),
                // Date
                const Text(
                  'Date',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8FC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateFormat.format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF333333),
                              fontFamily: 'Roboto',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Time Fields (Side by side)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Start time',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF333333),
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectStartTime,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F8FC),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Text(
                                _startTime,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF333333),
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'End time',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF333333),
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectEndTime,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F8FC),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Text(
                                _endTime,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF333333),
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                      fontFamily: 'Roboto',
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter task description',
                      hintStyle: TextStyle(
                        color: Color(0xFF999999),
                        fontFamily: 'Roboto',
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Add category section
                const Text(
                  'Add category.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedCategory ?? 'Select category',
                          style: TextStyle(
                            fontSize: 16,
                            color: _selectedCategory != null
                                ? const Color(0xFF333333)
                                : const Color(0xFF999999),
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _addCustomCategory,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Color(0xFF333333),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Category chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableCategories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return GestureDetector(
                      onTap: () => _selectCategory(category),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFEDE7F6)
                              : _getCategoryColor(category),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected
                                ? const Color(0xFF7E57C2)
                                : _getCategoryTextColor(category),
                            fontFamily: 'Roboto',
                            fontWeight: isSelected
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                // Create button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF4A69F0),
                        Color(0xFF6C8CF0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      widget.task != null ? 'Update Task' : 'Create a new task',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
