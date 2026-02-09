import 'package:flutter/material.dart';
import 'dart:async';

class SyncSuccessScreen extends StatefulWidget {
  final VoidCallback? onComplete;
  final Duration autoCloseDelay;

  const SyncSuccessScreen({
    super.key,
    this.onComplete,
    this.autoCloseDelay = const Duration(seconds: 2),
  });

  @override
  State<SyncSuccessScreen> createState() => _SyncSuccessScreenState();
}

class _SyncSuccessScreenState extends State<SyncSuccessScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoClose();
  }

  void _startAutoClose() {
    _timer = Timer(widget.autoCloseDelay, () {
      if (mounted) {
        if (widget.onComplete != null) {
          widget.onComplete!();
        } else {
          // Navigate back to previous screen
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            // If no previous screen, navigate to home
            Navigator.of(context).pushReplacementNamed('/home');
          }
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Synchronization completed successfully!',
                style: TextStyle(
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
