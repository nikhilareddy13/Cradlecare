import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

class FirebaseConfig {
  static Future<void> initialize() async {
    // Initialize Firebase Core
    await Firebase.initializeApp();

    // Initialize Firebase App Check
    await FirebaseAppCheck.instance.activate(
      // Use debug provider for development
      androidProvider: kDebugMode
          ? AndroidProvider.debug
          : AndroidProvider.playIntegrity,
      // For iOS, you would use:
      // appleProvider: kDebugMode
      //     ? AppleProvider.debug
      //     : AppleProvider.appAttest,
    );
  }

  static void handleFirebaseError(dynamic error) {
    if (kDebugMode) {
      print('Firebase Error: $error');
    }

    // Handle specific Firebase errors
    if (error.toString().contains('BILLING_NOT_ENABLED')) {
      throw Exception(
        'Firebase billing is not enabled. Please enable billing in your Firebase console to use Phone Authentication.',
      );
    }

    if (error.toString().contains('AppCheckProvider')) {
      throw Exception(
        'Firebase App Check is not properly configured. Please check your App Check settings.',
      );
    }

    // Re-throw the original error if it's not a known Firebase error
    throw error;
  }
}
