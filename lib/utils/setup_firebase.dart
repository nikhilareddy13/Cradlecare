import 'package:firebase_core/firebase_core.dart';
import '../services/firebase_initializer.dart';

/// Run this script to set up Firebase with all collections and data
/// Usage: Call setupFirebase() from your main function or setup screen
Future<void> setupFirebase() async {
  try {
    print('🚀 Starting Firebase setup...');
    
    // Initialize Firebase if not already done
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    
    // Run the full initialization
    await FirebaseInitializer.fullInitialization();
    
    print('🎉 Firebase setup completed successfully!');
    print('');
    print('✅ Collections created:');
    print('   - users (with subcollections)');
    print('   - babies (with subcollections)');
    print('   - shared_notes');
    print('   - todos');
    print('   - reminders');
    print('   - shopping_items');
    print('   - photos');
    print('   - dad_journal');
    print('');
    print('✅ Storage structure created');
    print('✅ Sample data added');
    print('');
    print('🎯 Your Firebase is now ready for use!');
    
  } catch (e) {
    print('❌ Setup failed: $e');
    print('');
    print('🔧 Troubleshooting:');
    print('   1. Make sure Firebase is configured in your project');
    print('   2. Check your internet connection');
    print('   3. Verify Firebase rules allow write access');
    print('   4. Check console for detailed error messages');
    
    rethrow;
  }
}

/// Quick setup for development/testing
Future<void> quickSetup() async {
  try {
    print('⚡ Quick Firebase setup...');
    
    await FirebaseInitializer.initializeFirebase();
    
    print('✅ Quick setup completed!');
  } catch (e) {
    print('❌ Quick setup failed: $e');
    rethrow;
  }
}

/// Reset all data (use with caution)
Future<void> resetFirebase() async {
  try {
    print('⚠️  Resetting Firebase data...');
    
    await FirebaseInitializer.resetAllData();
    
    print('✅ Reset completed!');
  } catch (e) {
    print('❌ Reset failed: $e');
    rethrow;
  }
}