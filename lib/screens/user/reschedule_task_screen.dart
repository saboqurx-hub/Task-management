import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';
import '../../widgets/main_navigator.dart';

class RescheduleTaskScreen extends StatefulWidget {
  final String taskId;

  const RescheduleTaskScreen({super.key, required this.taskId});

  @override
  State<RescheduleTaskScreen> createState() => _RescheduleTaskScreenState();
}

class _RescheduleTaskScreenState extends State<RescheduleTaskScreen> {
  late Task _task;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  String _startTime = '10:00';
  String _endTime = '11:30';
  final TextEditingController _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final task = taskProvider.getTaskById(widget.taskId);
    if (task != null) {
      _task = task;
      _selectedDate = task.date.add(const Duration(days: 3));
      _startTime = task.startTime;
      _endTime = task.endTime;
      _reasonController.text = '';
    } else {
      _task = Task(
        id: '',
        title: '',
        description: '',
        date: DateTime.now(),
        startTime: '10:00',
        endTime: '12:00',
        category: '',
        userId: '',
      );
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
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
    if (timeParts.length >= 2) {
      try {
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
      } catch (e) {
        // Handle parse error
      }
    }
  }

  Future<void> _selectEndTime() async {
    final timeParts = _endTime.split(':');
    if (timeParts.length >= 2) {
      try {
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
      } catch (e) {
        // Handle parse error
      }
    }
  }

  void _confirmReschedule() {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    taskProvider.rescheduleTask(
      widget.taskId,
      _selectedDate,
      _startTime,
      _endTime,
    );

    // Navigate back and show success message
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task rescheduled successfully!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMM dd, yyyy');

    return Scaffold(
      backgroundColor: Colors.white,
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
        title: const Text(
          'Rescheduling Details',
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Title',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                  fontFamily: 'Roboto',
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
                        _task.title,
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
              const SizedBox(height: 24),
              // New Date
              const Text(
                'New Date',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                  fontFamily: 'Roboto',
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              // Start and Ends Times (Side by side)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Start',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF999999),
                            fontFamily: 'Roboto',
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
                          'Ends',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF999999),
                            fontFamily: 'Roboto',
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
              // Reason for rescheduling
              const Text(
                'Reason for rescheduling',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextFormField(
                  controller: _reasonController,
                  maxLines: 5,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF333333),
                    fontFamily: 'Roboto',
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Enter reason for rescheduling',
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
              const SizedBox(height: 32),
              // Confirm button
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
                  onPressed: _confirmReschedule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm new time',
                    style: TextStyle(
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
    );
  }
}
