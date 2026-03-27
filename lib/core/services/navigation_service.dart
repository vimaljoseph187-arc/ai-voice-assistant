import 'package:flutter/material.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Future<dynamic> navigateTo(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);
  }

  static Future<dynamic> navigateToReplacement(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(routeName, arguments: arguments);
  }

  static Future<dynamic> navigateToAndRemoveUntil(String routeName, {dynamic arguments}) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void goBack() {
    if (navigatorKey.currentState!.canPop()) {
      navigatorKey.currentState!.pop();
    }
  }

  static void goBackWithResult(dynamic result) {
    if (navigatorKey.currentState!.canPop()) {
      navigatorKey.currentState!.pop(result);
    }
  }

  // Fixed: Renamed to avoid conflict with global showDialog function
  static Future<T?> showAppDialog<T>(Widget dialog) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      return showDialog<T>(
        context: context,
        builder: (BuildContext context) => dialog,
      );
    }
    throw Exception('No navigator context available');
  }

  // Fixed: Renamed to avoid conflict
  static Future<T?> showAppBottomSheet<T>(Widget sheet) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      return showModalBottomSheet<T>(
        context: context,
        builder: (BuildContext context) => sheet,
      );
    }
    throw Exception('No navigator context available');
  }

  static void showSnackBar(String message, {Duration duration = const Duration(seconds: 3)}) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
        ),
      );
    }
  }

  static void showToast(String message) {
    showSnackBar(message, duration: const Duration(seconds: 2));
  }

  // Additional utility methods
  static Future<T?> showCustomDialog<T>({
    required String title,
    required String content,
    List<Widget>? actions,
  }) {
    return showAppDialog<T>(
      AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: actions ?? [
          TextButton(
            onPressed: () => goBack(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static Future<T?> showConfirmationDialog<T>({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    return showAppDialog<T>(
      AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => goBack(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              goBack();
              onConfirm();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  static Future<T?> showLoadingDialog<T>({String message = 'Loading...'}) {
    return showAppDialog<T>(
      Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }
}