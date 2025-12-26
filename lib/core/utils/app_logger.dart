import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Small debug logger.
// Prints only in debug builds by default (kDebugMode).
// Use tags to filter messages in the console.
class AppLogger {
  // Can be turned off manually if needed.
  static bool enabled = kDebugMode;

  // Debug log.
  static void d(String message, {String tag = 'APP'}) {
    if (!enabled) {
      return;
    }
    debugPrint('[$tag] $message');
  }

  // Error log.
  static void e(String message, {String tag = 'APP', Object? error, StackTrace? stackTrace}) {
    if (!enabled) {
      return;
    }
    debugPrint('[$tag] ERROR: $message');
    if (error != null) {
      debugPrint('[$tag] $error');
    }
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  // Convenience helper to show a debug-only snackbar.
  // (Not used heavily; main app snackbars are driven by notifiers.)
  static void snack(BuildContext context, String message) {
    if (!enabled) {
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
