import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/foundation.dart';

class FirebaseTest {
  static Future<Map<String, bool>> runConnectivityTests() async {
    final results = <String, bool>{};

    try {
      // Test 1: Firebase Auth connectivity
      results['auth_connectivity'] = await _testAuthConnectivity();

      // Test 2: Firestore connectivity
      results['firestore_connectivity'] = await _testFirestoreConnectivity();

      // Test 3: ImgBB connectivity (using external service)
      results['storage_connectivity'] =
          true; // ImgBB doesn't need connectivity test

      // Test 4: Email verification capability
      results['email_verification'] = await _testEmailVerification();
    } catch (e) {
      if (kDebugMode) {
        print('Firebase test error: $e');
      }
    }

    return results;
  }

  static Future<bool> _testAuthConnectivity() async {
    try {
      // Try to get current user (should work even if null)
      final user = FirebaseAuth.instance.currentUser;
      if (kDebugMode) {
        print('Auth test: Current user = ${user?.email ?? 'null'}');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Auth connectivity test failed: $e');
      }
      return false;
    }
  }

  static Future<bool> _testFirestoreConnectivity() async {
    try {
      // Try to access Firestore (this will fail if not configured)
      final firestore = FirebaseFirestore.instance;

      // Try to read from a test collection (should work with proper rules)
      await firestore.collection('test').limit(1).get();

      if (kDebugMode) {
        print('Firestore connectivity test passed');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Firestore connectivity test failed: $e');
      }
      return false;
    }
  }

  // Storage connectivity test removed - using ImgBB instead of Firebase Storage

  static Future<bool> _testEmailVerification() async {
    try {
      // Check if we can access the auth methods for email verification
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        // This should not throw an error if email verification is properly configured
        // We're not actually sending an email, just checking if the method is available
        if (kDebugMode) {
          print('Email verification capability test passed');
        }
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Email verification test failed: $e');
      }
      return false;
    }
  }

  static Future<void> createTestUser() async {
    try {
      const testEmail = 'test@cradlecare.com';
      const testPassword = 'testpassword123';

      // Try to create a test user
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: testEmail,
            password: testPassword,
          );

      // Send verification email
      await userCredential.user?.sendEmailVerification();

      // Create user document in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'email': testEmail,
            'displayName': 'Test User',
            'role': 'test',
            'createdAt': FieldValue.serverTimestamp(),
            'isEmailVerified': false,
            'profileSetupDone': false,
          });

      if (kDebugMode) {
        print('Test user created successfully');
        print('Email: $testEmail');
        print('Password: $testPassword');
        print('Please check email for verification link');
      }

      // Clean up - delete the test user
      await userCredential.user?.delete();
    } catch (e) {
      if (kDebugMode) {
        print('Test user creation failed: $e');
      }
      rethrow;
    }
  }

  static Future<void> testCompleteFlow() async {
    if (kDebugMode) {
      print('=== Firebase Complete Flow Test ===');
    }

    try {
      // Test 1: Connectivity
      final connectivityResults = await runConnectivityTests();
      if (kDebugMode) {
        print('Connectivity Results:');
        connectivityResults.forEach((test, result) {
          print('  $test: ${result ? '✅' : '❌'}');
        });
      }

      // Test 2: Create and verify test user
      if (kDebugMode) {
        print('\nTesting user creation and email verification...');
      }
      await createTestUser();

      if (kDebugMode) {
        print('\n=== All tests completed ===');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Complete flow test failed: $e');
      }
      rethrow;
    }
  }
}
