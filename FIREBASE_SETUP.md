# 🔥 Firebase Setup Guide

This guide will help you set up Firebase for your CradleCare app with all the required collections and data structures.

## 🚀 Quick Setup

### Method 1: Using the App UI (Recommended)
1. Run your Flutter app
2. The app will open on the Firebase Setup screen
3. Click "Initialize Firebase" button
4. Wait for the setup to complete

### Method 2: Using Code
```dart
import 'lib/utils/setup_firebase.dart';

// In your main function or setup screen
await setupFirebase();
```

### Method 3: Using Test Script
```bash
flutter run test_firebase_setup.dart
```

## 📋 What Gets Created

### Collections
- `users` - User profiles and personal data
- `babies` - Baby profiles and growth data
- `shared_notes` - Shared notes between parents
- `todos` - Task management
- `reminders` - Reminder system
- `shopping_items` - Shopping lists
- `photos` - Photo gallery
- `dad_journal` - Dad's journal entries

### Subcollections
- `users/{userId}/weightTracker` - Weight tracking for mothers
- `users/{userId}/medications` - Medicine tracking
- `users/{userId}/mood_journal` - Mood tracking
- `babies/{babyId}/sleepLogs` - Sleep tracking
- `babies/{babyId}/feedingLogs` - Feeding tracking
- `babies/{babyId}/medicalRecords` - Medical records

### Storage Structure
```
/users/{userId}/profile_pictures/
/babies/{babyId}/photos/month_{1-12}/
/babies/{babyId}/medical_records/
/shared/documents/
```

## 🔧 Manual Setup (if needed)

If you prefer to set up Firebase manually:

### 1. Firestore Database
1. Go to Firebase Console → Firestore Database
2. Create database in test mode
3. Copy the security rules from `firebase_rules/firestore.rules`

### 2. Firebase Storage
1. Go to Firebase Console → Storage
2. Create storage bucket
3. Copy the security rules from `firebase_rules/storage.rules`

### 3. Authentication
1. Go to Firebase Console → Authentication
2. Enable Phone authentication
3. Enable Email/Password authentication (optional)

## 🎯 Using Firebase Services

### Import the service
```dart
import 'lib/services/firebase_service.dart';
```

### Example Usage
```dart
// Add a sleep log
await FirebaseService.addSleepLog(
  babyId: 'baby123',
  startTime: DateTime.now(),
  endTime: DateTime.now().add(Duration(hours: 8)),
  napOrNight: 'Night',
  notes: 'Good sleep',
  parent: 'Mom',
);

// Get sleep logs
final stream = FirebaseService.getSleepLogs('baby123');

// Add a feeding log
await FirebaseService.addFeedingLog(
  babyId: 'baby123',
  feedType: 'Breastfeeding',
  time: DateTime.now(),
  notes: 'Good feeding',
  parent: 'Mom',
  babyMonth: 3,
);
```

## 📱 Firebase Status Widget

Add this widget to check Firebase status:

```dart
import 'lib/widgets/firebase_status_widget.dart';

// In your widget
FirebaseStatusWidget()
```

## 🔍 Troubleshooting

### Common Issues

1. **Permission Denied**
   - Check Firestore security rules
   - Ensure user is authenticated
   - Verify collection paths

2. **Collections Not Created**
   - Run the initialization again
   - Check Firebase console for errors
   - Verify internet connection

3. **Sample Data Missing**
   - Run `FirebaseInitializer.createSampleData()`
   - Check if user is logged in
   - Verify Firebase rules allow writes

### Debug Commands
```dart
// Check if initialized
final isInit = await FirebaseInitializer.isInitialized();

// Reset all data (use with caution)
await FirebaseInitializer.resetAllData();

// Create sample data only
await FirebaseInitializer._createSampleData();
```

## 🛡️ Security Rules

### Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /babies/{babyId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.parents;
    }
    
    // ... other rules
  }
}
```

### Storage Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 📈 Next Steps

1. **Test the Setup**
   - Run the app
   - Try adding sleep logs
   - Test photo uploads
   - Verify real-time updates

2. **Customize Data**
   - Modify collection structures in `firebase_initializer.dart`
   - Add your own sample data
   - Update security rules as needed

3. **Deploy**
   - Update Firebase rules for production
   - Set up proper indexes
   - Configure backup strategies

## 🆘 Support

If you encounter issues:
1. Check the Firebase Console for errors
2. Review the security rules
3. Verify your Firebase configuration
4. Check the debug logs in the app

Happy parenting! 👶✨