import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_initializer.dart';

class AutoFirebaseInit {
  static bool _hasInitialized = false;

  /// Automatically initialize Firebase when user signs in
  static Future<void> initializeOnLogin() async {
    if (_hasInitialized) return;

    try {
      print('🔄 Auto-initializing Firebase...');
      
      // Check if already initialized
      final isInitialized = await FirebaseInitializer.isInitialized();
      if (isInitialized) {
        print('✅ Firebase already initialized');
        _hasInitialized = true;
        return;
      }

      // Initialize Firebase
      await FirebaseInitializer.fullInitialization();
      _hasInitialized = true;
      
      print('✅ Auto-initialization completed');
    } catch (e) {
      print('❌ Auto-initialization failed: $e');
      // Don't throw error, let user continue
    }
  }

  /// Initialize Firebase for current user only
  static Future<void> initializeForCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseInitializer.initializeFirebase();
      print('✅ Firebase initialized for user: ${user.uid}');
    } catch (e) {
      print('❌ Failed to initialize for user: $e');
    }
  }

  /// Check if initialization is needed
  static Future<bool> needsInitialization() async {
    return !(await FirebaseInitializer.isInitialized());
  }

  /// Reset initialization flag
  static void resetInitializationFlag() {
    _hasInitialized = false;
  }
}