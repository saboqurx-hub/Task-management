import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';

class BottomNavBar extends StatelessWidget {
  final int? currentIndex;

  const BottomNavBar({super.key, this.currentIndex});

  // Keep old constructor for backwards compatibility
  const BottomNavBar.withIndex({super.key, required int index}) : currentIndex = index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final navProvider = Provider.of<NavigationProvider>(context, listen: true);
    final activeIndex = currentIndex ?? navProvider.currentIndex;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Calendar icon (leftmost) with dot badge - navigates to Calendar (index 1)
              IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: activeIndex == 1 
                          ? theme.colorScheme.primary
                          : (isDark ? Colors.white : Colors.grey.shade400),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white : const Color(0xFF333333),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  // Navigate to Calendar using IndexedStack (no blocking route)
                  navProvider.goToCalendar();
                },
              ),
              // Pie chart icon (second from left) - Mark Task
              IconButton(
                icon: Icon(
                  Icons.pie_chart,
                  color: activeIndex == 2 
                      ? theme.colorScheme.primary
                      : (isDark ? Colors.white : Colors.grey.shade400),
                ),
                onPressed: () {
                  navProvider.goToMarkTask();
                },
              ),
              // Spacer for FAB (center)
              const SizedBox(width: 40),
              // Bell icon (second from right) with notification badge
              IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications,
                      color: activeIndex == 3 
                          ? theme.colorScheme.primary
                          : (isDark ? Colors.white : Colors.grey.shade400),
                    ),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  navProvider.goToReminders();
                },
              ),
              // Person icon (rightmost)
              IconButton(
                icon: Icon(
                  Icons.person,
                  color: isDark ? Colors.white : Colors.grey.shade400,
                ),
                onPressed: () {
                  navProvider.goToProfile();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
