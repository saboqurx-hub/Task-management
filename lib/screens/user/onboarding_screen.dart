import 'package:flutter/material.dart';
import 'login_screen.dart';

// Screen 1, Screen 2, Screen 3
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Enjoy your time',
      subtitle:
          'When You Are Confused About How\nTo Manage Your Tasks, Come To Us.',
      illustration: _buildIllustration1(),
      hasBlueBackground: false,
    ),
    OnboardingPage(
      title: 'Manage your tasks and\nduties easily.',
      subtitle: '',
      illustration: _buildIllustration2(),
      hasBlueBackground: false,
    ),
    OnboardingPage(
      title: 'Plan your day efficiently with PowerSM.',
      subtitle: '',
      illustration: _buildIllustration3(),
      hasBlueBackground: true,
    ),
  ];

  static Widget _buildIllustration1() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      child: Image.asset(
        'assets/images/onboarding_time_management.png.png',
        fit: BoxFit.contain,
      ),
    );
  }

  static Widget _buildIllustration2() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      child: Image.asset(
        'assets/images/onboarding_task_planning.png.png',
        fit: BoxFit.contain,
      ),
    );
  }

  static Widget _buildIllustration3() {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Image.asset(
        'assets/images/onboarding_daily_plan.png.png',
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // PageView handles all screens
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              final page = _pages[index];

              // Screen 3 has special layout: dark blue top section, white bottom section (centered mobile card)
              if (index == 2) {
                // Determine if we're on mobile or web/desktop
                final isMobile = screenWidth < 600;
                final cardWidth = isMobile ? screenWidth : 400.0;

                return Center(
                  child: Container(
                    width: cardWidth,
                    height: screenHeight,
                    constraints: BoxConstraints(
                      maxWidth: cardWidth,
                      maxHeight: screenHeight,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        // Top section: Dark blue background with illustration (65% of card)
                        Expanded(
                          flex: 65,
                          child: Container(
                            width: double.infinity,
                            color: const Color(0xFF193E6F),
                            child: Center(
                              child: page.illustration,
                            ),
                          ),
                        ),
                        // Bottom section: White background with title, pagination, button (35% of card)
                        Expanded(
                          flex: 35,
                          child: Container(
                            width: double.infinity,
                            color: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.1,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Title
                                Text(
                                  page.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF333333),
                                    fontFamily: 'Roboto',
                                    height: 1.2,
                                  ),
                                ),
                                // Spacing before pagination
                                SizedBox(height: screenHeight * 0.04),
                                // Pagination indicator
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    3,
                                    (dotIndex) => Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: dotIndex == 2
                                            ? Colors.black
                                            : const Color(0xFFD9D9D9),
                                      ),
                                    ),
                                  ),
                                ),
                                // Spacing before button
                                SizedBox(height: screenHeight * 0.04),
                                // "To start" button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                const LoginScreen()),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6C8CF0),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      'To start',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                // Bottom spacing
                                SizedBox(height: screenHeight * 0.04),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Screens 1 and 2: Original layout with SafeArea
              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.1,
                    vertical: screenHeight * 0.05,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 3,
                        child: page.illustration,
                      ),
                      SizedBox(height: screenHeight * 0.06),
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                          fontFamily: 'Roboto',
                          height: 1.2,
                        ),
                      ),
                      if (page.subtitle.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          page.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: Color(0xFF777777),
                            fontFamily: 'Roboto',
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          // Pagination overlay for screens 1 and 2 only
          if (!isLastPage)
            Positioned(
              bottom: screenHeight * 0.04,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: screenHeight * 0.08),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentPage
                                ? Colors.black
                                : const Color(0xFFD9D9D9),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String subtitle;
  final Widget illustration;
  final bool hasBlueBackground;

  OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.illustration,
    this.hasBlueBackground = false,
  });
}
