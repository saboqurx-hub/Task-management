import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'register_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/task_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'backing@gmail.com');
  final _passwordController = TextEditingController();
  final bool _obscurePassword = true;
  bool _isLoading = false;
  bool _emailCleared = false;
  bool _passwordCleared = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.1,
            vertical: 40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title: "Welcome back"
              const Text(
                'Welcome back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 8),
              // Subtitle: "Log in to your account"
              const Text(
                'Log in to your account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  color: Color(0xFF777777),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 40),
              // Google Sign-in icon (centered)
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/google-logo.jpg',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Separator: "Or log in with"
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Or log in with',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Two buttons side by side: "TO ENTER" and "REGISTER"
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C8CF0),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'TO ENTER',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Roboto',
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const RegisterScreen()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black, width: 1),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'REGISTER',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Email input field
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                onTap: () {
                  // Clear sample text on first tap
                  if (!_emailCleared &&
                      _emailController.text == 'backing@gmail.com') {
                    setState(() {
                      _emailController.clear();
                      _emailCleared = true;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: 'backing@gmail.com',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  errorText: _validateEmail(),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 16),
              // Password input field
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onTap: () {
                  // Clear sample text on first tap if empty
                  if (!_passwordCleared && _passwordController.text.isEmpty) {
                    setState(() {
                      _passwordCleared = true;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: '..........',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  errorText: _validatePassword(),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF333333),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 8),
              // "Forgot your password?" link (right-aligned)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // UI only - no logic
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Forgot your password?',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Primary "TO ENTER" button at bottom
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C8CF0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'TO ENTER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateEmail() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword() {
    final password = _passwordController.text;
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> _handleLogin() async {
    // Validate fields
    final emailError = _validateEmail();
    final passwordError = _validatePassword();

    if (emailError != null || passwordError != null) {
      setState(() {}); // Trigger rebuild to show errors
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Use unified login method
      final result = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        // Extract role from response
        // Expected structure: {success, message, data: {token, user: {id, email, role}}}
        // Fallback: {success, message, data: {id, name, email, ...}} (old structure)
        final dataField = result['data'] as Map<String, dynamic>?;
        if (dataField == null) {
          throw Exception('Invalid response: data field is missing');
        }

        Map<String, dynamic>? userData;

        // Check if data has 'user' key (new structure: data: {token, user: {...}})
        if (dataField.containsKey('user') &&
            dataField['user'] is Map<String, dynamic>) {
          userData = dataField['user'] as Map<String, dynamic>;
        }
        // Fallback: data contains user fields directly (old structure: data: {id, name, email, ...})
        else if (dataField.containsKey('id') ||
            dataField.containsKey('email')) {
          // Old structure - data field IS the user data
          userData = dataField;
        }

        if (userData == null) {
          throw Exception(
              'Invalid response: user field is missing. Data keys: ${dataField.keys.toList()}');
        }

        // Extract role from user data
        String role = (userData['role']?.toString() ?? '').toLowerCase();

        // If role is not in userData, try to determine from email/username (fallback)
        if (role.isEmpty) {
          final email = (userData['email']?.toString() ?? '').toLowerCase();
          final username =
              (userData['username']?.toString() ?? '').toLowerCase();
          if (email == 'admin@taskmgs.com' || username == 'admin') {
            role = 'admin';
          } else {
            role = 'user';
          }
        }

        // Redirect based on role - works for both admin and user
        if (role == 'admin') {
          // Load admin data before navigating
          final userProvider =
              Provider.of<UserProvider>(context, listen: false);
          final taskProvider =
              Provider.of<TaskProvider>(context, listen: false);

          await Future.wait([
            userProvider.loadUsers(),
            taskProvider.loadTasks(),
          ]);

          // Navigate to admin dashboard
          Navigator.pushReplacementNamed(context, '/admin-dashboard');
        } else {
          // Navigate to user home screen
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    } catch (e) {
      if (!mounted) return;

      // Show error message with better formatting
      String errorMessage = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

// Google Logo Painter - draws the colorful Google "G"
class GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Google logo colors
    const blue = Color(0xFF4285F4);
    const red = Color(0xFFEA4335);
    const yellow = Color(0xFFFBBC05);
    const green = Color(0xFF34A853);

    // Draw the Google "G" logo
    // Blue section (top right quadrant)
    final bluePaint = Paint()
      ..color = blue
      ..style = PaintingStyle.fill;

    final bluePath = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius, center.dy - radius)
      ..lineTo(center.dx + radius, center.dy)
      ..arcToPoint(
        Offset(center.dx, center.dy),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // Red section (top left)
    final redPaint = Paint()
      ..color = red
      ..style = PaintingStyle.fill;

    final redPath = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..arcToPoint(
        Offset(center.dx - radius, center.dy),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(redPath, redPaint);

    // Yellow section (bottom left)
    final yellowPaint = Paint()
      ..color = yellow
      ..style = PaintingStyle.fill;

    final yellowPath = Path()
      ..moveTo(center.dx - radius, center.dy)
      ..arcToPoint(
        Offset(center.dx, center.dy + radius),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // Green section (bottom right)
    final greenPaint = Paint()
      ..color = green
      ..style = PaintingStyle.fill;

    final greenPath = Path()
      ..moveTo(center.dx, center.dy + radius)
      ..lineTo(center.dx + radius, center.dy + radius)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Draw white center circle
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.55, whitePaint);

    // Draw the "G" shape in blue
    final gPaint = Paint()
      ..color = blue
      ..style = PaintingStyle.fill;

    // Draw the "G" letter shape
    final gPath = Path()
      ..moveTo(center.dx + radius * 0.15, center.dy)
      ..lineTo(center.dx + radius * 0.4, center.dy)
      ..lineTo(center.dx + radius * 0.4, center.dy - radius * 0.15)
      ..lineTo(center.dx + radius * 0.25, center.dy - radius * 0.15)
      ..lineTo(center.dx + radius * 0.25, center.dy - radius * 0.05)
      ..lineTo(center.dx + radius * 0.35, center.dy - radius * 0.05)
      ..lineTo(center.dx + radius * 0.35, center.dy + radius * 0.15)
      ..lineTo(center.dx + radius * 0.15, center.dy + radius * 0.15)
      ..close();

    canvas.drawPath(gPath, gPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
