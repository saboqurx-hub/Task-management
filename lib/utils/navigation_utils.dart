import 'package:flutter/material.dart';
import '../widgets/main_navigator.dart';

/// Safe navigation utility functions to prevent screen stacking

/// Navigate to home screen, clearing the entire stack
void goToHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const MainNavigator()),
    (route) => false, // Remove all previous routes
  );
}

/// Navigate to a screen, replacing current one
void navigateReplace(BuildContext context, String route, {Object? arguments}) {
  Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
}

/// Navigate to a screen (will be popped back)
void navigatePush(BuildContext context, String route, {Object? arguments}) {
  Navigator.of(context).pushNamed(route, arguments: arguments);
}

/// Pop back safely
void navigatePop(BuildContext context) {
  if (Navigator.of(context).canPop()) {
    Navigator.of(context).pop();
  } else {
    // If no route to pop, go to home
    goToHome(context);
  }
}

/// Pop until reaching home screen
void popUntilHome(BuildContext context) {
  Navigator.of(context).popUntil((route) => 
    route.settings.name == '/home' || route.isFirst
  );
}
