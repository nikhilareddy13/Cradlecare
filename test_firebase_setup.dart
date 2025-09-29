import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'lib/utils/setup_firebase.dart';

/// Run this file to test Firebase setup
/// Usage: flutter run test_firebase_setup.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized');
    
    // Setup Firebase collections and data
    await setupFirebase();
    
    print('🎉 Test completed successfully!');
    
  } catch (e) {
    print('❌ Test failed: $e');
  }
}