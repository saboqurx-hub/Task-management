import 'package:flutter/material.dart';
import 'dart:async';

class TaskSuccessScreen extends StatefulWidget {
  final bool isUpdate;
  final Duration autoCloseDelay;

  const TaskSuccessScreen({
    super.key,
    this.isUpdate = false,
    this.autoCloseDelay = const Duration(seconds: 2),
  });

  @override
  State<TaskSuccessScreen> createState() => _TaskSuccessScreenState();
}

class _TaskSuccessScreenState extends State<TaskSuccessScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoClose();
  }

  void _startAutoClose() {
    _timer = Timer(widget.autoCloseDelay, () {
      if (mounted) {
        // Navigate back to previous screen
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          // If no previous screen, navigate to home
          Navigator.of(context).pushReplacementNamed('/home');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Large circular icon with blue checkmark
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFA3BFFC),
                  width: 3,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.check,
                  color: Color(0xFFA3BFFC),
                  size: 60,
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Success message
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                widget.isUpdate
                    ? 'Task updated successfully!'
                    : 'Task created successfully!',
                style: const TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 16,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
