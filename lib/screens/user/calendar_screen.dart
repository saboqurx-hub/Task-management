import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../models/task.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();

  // Time slots to display
  final List<int> _timeSlots = [7, 8, 9, 10, 11, 13, 18];
  
  // Cache for tasks - loaded once and preserved by IndexedStack
  List<Task> _cachedTasks = [];
  bool _isLoading = false;
  bool _isLoadingInProgress = false; // Prevent multiple simultaneous calls

  @override
  void initState() {
    super.initState();
    // Ensure we start with today
    _selectedDate = DateTime.now();
    // Load today's tasks after first frame - use Future.microtask to avoid blocking
    Future.microtask(() {
      if (mounted) {
        _loadTasksForDate(_selectedDate);
      }
    });
  }

  Future<void> _loadTasksForDate(DateTime date) async {
    // Prevent multiple simultaneous API calls
    if (_isLoadingInProgress || !mounted) return;
    
    // Mark as loading in progress immediately
    _isLoadingInProgress = true;
    
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Use cached user info from login - do not call /me API
    final userId = authProvider.currentUser?.id;
    
    if (userId == null || userId.isEmpty) {
      // No user ID available - set empty state
      _isLoadingInProgress = false;
      if (mounted) {
        setState(() {
          _isLoading = false;
          _cachedTasks = [];
        });
      }
      return;
    }
    
    // Set loading state - ensure UI remains clickable
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    
    try {
      // Load tasks for the selected date from backend
      // This will call: list.php?user_id=...&date=YYYY-MM-DD
      await taskProvider.loadTasks(date: date, userId: userId);
      
      if (!mounted) {
        _isLoadingInProgress = false;
        return;
      }
      
      // Filter and sort tasks for selected date
      final allTasks = taskProvider.getUserTasks(userId);
      final filteredTasks = allTasks
          .where((task) {
            return task.date.year == date.year &&
                   task.date.month == date.month &&
                   task.date.day == date.day;
          })
          .toList()
        ..sort((a, b) {
          try {
            final aTime = int.parse(a.startTime.split(':')[0]);
            final bTime = int.parse(b.startTime.split(':')[0]);
            return aTime.compareTo(bTime);
          } catch (e) {
            return 0;
          }
        });
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _cachedTasks = filteredTasks;
        });
      }
    } catch (error) {
      // Log error but don't block UI
      debugPrint('Error loading tasks: $error');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _cachedTasks = [];
        });
      }
    } finally {
      // ALWAYS reset loading flag - critical to prevent freeze
      _isLoadingInProgress = false;
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
                  final navProvider = Provider.of<NavigationProvider>(context, listen: false);
                  navProvider.goToHome();
                },
              ),
              title: const Text(
                'Calendar',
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
                    final navProvider = Provider.of<NavigationProvider>(context, listen: false);
                    navProvider.goToHome();
                  },
                  tooltip: 'Go Home',
                ),
              ],
            ),
          ),
        ),
        // Body Content - Always show content, loading indicator is non-blocking
        Expanded(
          child: Container(
            color: const Color(0xFFF8F8FC),
            child: SafeArea(
              top: false,
              child: Stack(
                children: [
                  // Calendar content - always visible and clickable
                  _buildCalendarContent(context),
                  // Loading overlay - visual only, does NOT block touches
                  if (_isLoading)
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring: true, // Ignore touches on overlay only
                        child: Container(
                          color: Colors.white.withOpacity(0.3),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarContent(BuildContext context) {
    // Use cached tasks - already filtered and sorted for selected date
    final dayTasks = _cachedTasks;

    // Generate dates for the week (Sunday to Saturday)
    final today = _selectedDate;
    final weekday = today.weekday; // 1 = Monday, 7 = Sunday
    final daysFromSunday = weekday == 7 ? 0 : weekday;
    final weekStart = today.subtract(Duration(days: daysFromSunday));
    final weekDates = List.generate(7, (index) => weekStart.add(Duration(days: index)));

    return Column(
      children: [
        // Date selector
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(
                color: Color(0xFFE0E0E0),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDates.map((date) {
              final isSelected = date.year == _selectedDate.year &&
                                 date.month == _selectedDate.month &&
                                 date.day == _selectedDate.day;
              
              return GestureDetector(
                onTap: () {
                  // Only reload if date actually changed
                  if (date.year != _selectedDate.year ||
                      date.month != _selectedDate.month ||
                      date.day != _selectedDate.day) {
                    setState(() {
                      _selectedDate = date;
                    });
                    _loadTasksForDate(date);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF4A69F0) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('EEE').format(date).substring(0, 3),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : const Color(0xFF333333),
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date.day.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF333333),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Timeline - Show all tasks for the selected date
        Expanded(
          child: dayTasks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks for this date',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: dayTasks.length,
                  itemBuilder: (context, index) {
                    final task = dayTasks[index];
                    final startHour = int.tryParse(task.startTime.split(':')[0]) ?? 0;
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Time label
                          SizedBox(
                            width: 60,
                            child: Text(
                              task.startTime,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF333333),
                                fontFamily: 'Roboto',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Event card
                          Expanded(
                            child: _buildEventCard(task, startHour),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEventCard(Task task, int hour) {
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

    // First event card should be blue (active/selected), others white
    // In the design, the first event at 07:00 is blue
    final isFirstEvent = hour == _timeSlots.first;
    final isSelected = isFirstEvent;

    // Format time string to match design: "07:00 - 08:00 in the morning"
    final timeFormat = DateFormat('HH:mm');
    final startTimeStr = timeFormat.format(startDateTime);
    final endTimeStr = timeFormat.format(endDateTime);
    final timeOfDay = _getTimeOfDay(startHour);
    final timeString = '$startTimeStr - $endTimeStr $timeOfDay';

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF4A69F0) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isSelected
            ? null
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF333333),
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            timeString,
            style: TextStyle(
              fontSize: 14,
              color: isSelected ? Colors.white.withOpacity(0.9) : const Color(0xFF666666),
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeOfDay(int hour) {
    if (hour < 12) {
      return 'in the morning';
    } else if (hour < 18) {
      return 'in the afternoon';
    } else {
      return 'in the evening';
    }
  }
}
