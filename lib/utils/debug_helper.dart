import 'package:flutter/foundation.dart';

class DebugHelper {
  static void log(String message) {
    if (kDebugMode) {
      print('🔥 Firebase: $message');
    }
  }

  static void error(String message, dynamic error) {
    if (kDebugMode) {
      print('❌ Firebase Error: $message');
      print('Error details: $error');
    }
  }

  static void success(String message) {
    if (kDebugMode) {
      print('✅ Firebase Success: $message');
    }
  }
}