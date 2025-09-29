import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:math';

class FirebaseInitializer {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Initialize Firebase with all required collections and data
  static Future<void> initializeFirebase() async {
    try {
      print('🔥 Starting Firebase initialization...');

      // Create all collections with proper structure
      await _createCollectionsStructure();

      // Create sample data if needed
      await _createSampleData();

      print('✅ Firebase initialization completed successfully!');
    } catch (e) {
      print('❌ Error initializing Firebase: $e');
      rethrow;
    }
  }

  /// Create all collection structures
  static Future<void> _createCollectionsStructure() async {
    print('📁 Creating collection structures...');

    // Create users collection structure
    await _createUsersCollection();

    // Create babies collection structure
    await _createBabiesCollection();

    // Create shared collections
    await _createSharedCollections();

    print('✅ Collection structures created');
  }

  /// Create users collection with proper structure
  static Future<void> _createUsersCollection() async {
    // Create a template user document (will be deleted after)
    final templateUserId =
        'template_user_${DateTime.now().millisecondsSinceEpoch}';

    await _firestore.collection('users').doc(templateUserId).set({
      'uid': templateUserId,
      'email': 'template@example.com',
      'phone': '+1234567890',
      'displayName': 'Template User',
      'role': 'mother', // or 'father'
      'createdAt': FieldValue.serverTimestamp(),
      'profilePicture': null,
      'initialWeight': 65.0,
      'currentWeight': 65.0,
      'dueDate': null,
      'isTemplate': true, // Mark as template
    });

    // Create subcollections for users
    await _createUserSubcollections(templateUserId);

    // Delete template user
    await _firestore.collection('users').doc(templateUserId).delete();
  }

  /// Create user subcollections
  static Future<void> _createUserSubcollections(String userId) async {
    // Weight tracker initial structure
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('weightTracker')
        .doc('initial')
        .set({
          'initialWeight': 65.0,
          'createdAt': FieldValue.serverTimestamp(),
        });

    // Weight tracker history entry
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('weightTracker')
        .doc('history')
        .collection('entries')
        .add({
          'weight': 65.0,
          'date': FieldValue.serverTimestamp(),
          'notes': 'Initial weight entry',
        });

    // Medications collection
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('medications')
        .add({
          'name': 'Sample Medication',
          'dose': '500mg',
          'frequency': 'Daily',
          'startDate': FieldValue.serverTimestamp(),
          'endDate': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: 30)),
          ),
          'notes': 'Sample medication entry',
          'takenDates': [],
          'createdAt': FieldValue.serverTimestamp(),
        });

    // Mood journal
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('mood_journal')
        .add({
          'mood': 3, // 0-4 scale
          'note': 'Sample mood entry',
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  /// Create babies collection with proper structure
  static Future<void> _createBabiesCollection() async {
    final templateBabyId =
        'template_baby_${DateTime.now().millisecondsSinceEpoch}';

    await _firestore.collection('babies').doc(templateBabyId).set({
      'name': 'Template Baby',
      'gender': 'male',
      'birthDate': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 90)),
      ),
      'birthWeight': 3.5,
      'birthHeight': 50.0,
      'parents': ['template_parent_1', 'template_parent_2'],
      'createdAt': FieldValue.serverTimestamp(),
      'growthTracking': {
        '1': {
          'weight': 4.0,
          'height': 52.0,
          'headCircumference': 35.0,
          'notes': 'First month growth',
          'updatedAt': FieldValue.serverTimestamp(),
        },
        '2': {
          'weight': 5.0,
          'height': 55.0,
          'headCircumference': 36.0,
          'notes': 'Second month growth',
          'updatedAt': FieldValue.serverTimestamp(),
        },
        '3': {
          'weight': 6.0,
          'height': 58.0,
          'headCircumference': 37.0,
          'notes': 'Third month growth',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      },
      'vaccinations': _getVaccinationTemplate(),
      'milestones': _getMilestonesTemplate(),
      'isTemplate': true,
    });

    // Create baby subcollections
    await _createBabySubcollections(templateBabyId);

    // Delete template baby
    await _firestore.collection('babies').doc(templateBabyId).delete();
  }

  /// Create baby subcollections
  static Future<void> _createBabySubcollections(String babyId) async {
    // Sleep logs
    await _firestore
        .collection('babies')
        .doc(babyId)
        .collection('sleepLogs')
        .add({
          'startTime': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 8)),
          ),
          'endTime': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 6)),
          ),
          'napOrNight': 'Night',
          'notes': 'Good night sleep',
          'parent': 'Mom',
          'createdAt': FieldValue.serverTimestamp(),
        });

    // Feeding logs
    await _firestore
        .collection('babies')
        .doc(babyId)
        .collection('feedingLogs')
        .add({
          'feedType': 'Breastfeeding',
          'time': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 2)),
          ),
          'notes': 'Good feeding session',
          'parent': 'Mom',
          'babyMonth': 3,
          'createdAt': FieldValue.serverTimestamp(),
        });

    // Medical records
    await _firestore
        .collection('babies')
        .doc(babyId)
        .collection('medicalRecords')
        .add({
          'visitDate': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(days: 7)),
          ),
          'doctor': 'Dr. Smith',
          'reason': 'Regular checkup',
          'diagnosis': 'Healthy baby',
          'medications': 'None',
          'notes': 'Baby is developing well',
          'attachments': [],
          'createdBy': 'template_parent_1',
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  /// Create shared collections
  static Future<void> _createSharedCollections() async {
    final templateBabyId = 'template_baby_shared';

    // Shared notes
    await _firestore.collection('shared_notes').add({
      'babyId': templateBabyId,
      'title': 'Sample Note',
      'content': 'This is a sample shared note about the baby.',
      'tags': ['important', 'milestone'],
      'createdBy': 'template_parent_1',
      'createdAt': FieldValue.serverTimestamp(),
      'lastModified': FieldValue.serverTimestamp(),
    });

    // Todos
    await _firestore.collection('todos').add({
      'babyId': templateBabyId,
      'task': 'Schedule pediatrician appointment',
      'category': 'Doctor Visits',
      'priority': 'High',
      'assignedTo': 'Mom',
      'completed': false,
      'dueDate': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 7)),
      ),
      'createdBy': 'template_parent_1',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Reminders
    await _firestore.collection('reminders').add({
      'babyId': templateBabyId,
      'title': 'Feeding time reminder',
      'category': 'Feeding',
      'reminderDate': Timestamp.fromDate(
        DateTime.now().add(const Duration(hours: 3)),
      ),
      'completed': false,
      'createdBy': 'template_parent_1',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Shopping items
    await _firestore.collection('shopping_items').add({
      'babyId': templateBabyId,
      'name': 'Diapers',
      'quantity': '2 packs',
      'category': 'Baby Essentials',
      'notes': 'Size 2, sensitive skin',
      'link': 'https://example.com/diapers',
      'assignedTo': 'dad',
      'priority': true,
      'purchased': false,
      'createdBy': 'template_parent_1',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Photos
    await _firestore.collection('photos').add({
      'babyId': templateBabyId,
      'imageUrl': 'https://via.placeholder.com/300x200?text=Baby+Photo',
      'caption': 'Baby\'s first smile',
      'month': 2,
      'isFavorite': true,
      'tags': ['smile', 'milestone'],
      'uploadedBy': 'template_parent_1',
      'uploadedAt': FieldValue.serverTimestamp(),
    });

    // Dad journal
    await _firestore.collection('dad_journal').add({
      'title': 'First Week as a Dad',
      'content':
          'Today I held my baby for the first time. It was an incredible feeling...',
      'userId': 'template_dad_1',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Clean up template data
    await _cleanupTemplateData(templateBabyId);
  }

  /// Get vaccination template
  static List<Map<String, dynamic>> _getVaccinationTemplate() {
    return [
      {
        'name': 'BCG',
        'ageInWeeks': 0,
        'scheduledDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 90)),
        ),
        'givenDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 90)),
        ),
        'location': 'City Hospital',
        'notes': 'No adverse reactions',
        'sideEffects': 'None',
        'completed': true,
        'info': 'Protects against tuberculosis',
      },
      {
        'name': 'Hepatitis B (1st dose)',
        'ageInWeeks': 0,
        'scheduledDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 90)),
        ),
        'givenDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 90)),
        ),
        'location': 'City Hospital',
        'notes': 'Given at birth',
        'sideEffects': 'Mild swelling',
        'completed': true,
        'info': 'Prevents Hepatitis B infection',
      },
      {
        'name': 'DTP (1st dose)',
        'ageInWeeks': 6,
        'scheduledDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 48)),
        ),
        'givenDate': null,
        'location': 'Pediatric Clinic',
        'notes': 'Scheduled for next week',
        'sideEffects': null,
        'completed': false,
        'info': 'Protects against diphtheria, tetanus, and pertussis',
      },
    ];
  }

  /// Get milestones template
  static List<Map<String, dynamic>> _getMilestonesTemplate() {
    return [
      {
        'title': 'First Smile',
        'description': 'Baby shows first social smile',
        'ageInMonths': 2,
        'achievedDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 30)),
        ),
        'notes': 'Beautiful first smile at mom',
        'achieved': true,
      },
      {
        'title': 'Holds Head Up',
        'description': 'Baby can hold head up while on tummy',
        'ageInMonths': 3,
        'achievedDate': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 7)),
        ),
        'notes': 'Strong neck control',
        'achieved': true,
      },
      {
        'title': 'Rolls Over',
        'description': 'Baby rolls from tummy to back',
        'ageInMonths': 4,
        'achievedDate': null,
        'notes': 'Working on this milestone',
        'achieved': false,
      },
      {
        'title': 'Sits Without Support',
        'description': 'Baby sits without support for short periods',
        'ageInMonths': 6,
        'achievedDate': null,
        'notes': 'Future milestone',
        'achieved': false,
      },
    ];
  }

  /// Create sample data for testing
  static Future<void> _createSampleData() async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      await _createSampleUserData(currentUser.uid);
    }
  }

  /// Create sample user data
  static Future<void> _createSampleUserData(String userId) async {
    print('👤 Creating sample user data...');

    // Create user profile
    await _firestore.collection('users').doc(userId).set({
      'uid': userId,
      'email': _auth.currentUser?.email ?? 'user@example.com',
      'phone': _auth.currentUser?.phoneNumber ?? '+1234567890',
      'displayName': _auth.currentUser?.displayName ?? 'New Parent',
      'role': 'mother', // Default role
      'createdAt': FieldValue.serverTimestamp(),
      'profilePicture': null,
      'initialWeight': 65.0,
      'currentWeight': 65.0,
      'dueDate': null,
    }, SetOptions(merge: true));

    // Create a sample baby
    final babyRef = await _firestore.collection('babies').add({
      'name': 'My Baby',
      'gender': 'male',
      'birthDate': Timestamp.fromDate(
        DateTime.now().subtract(const Duration(days: 60)),
      ),
      'birthWeight': 3.2,
      'birthHeight': 48.0,
      'parents': [userId],
      'createdAt': FieldValue.serverTimestamp(),
      'growthTracking': {
        '1': {
          'weight': 3.8,
          'height': 50.0,
          'headCircumference': 35.0,
          'notes': 'Healthy growth',
          'updatedAt': FieldValue.serverTimestamp(),
        },
        '2': {
          'weight': 4.5,
          'height': 53.0,
          'headCircumference': 36.0,
          'notes': 'Good development',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      },
      'vaccinations': _getVaccinationTemplate(),
      'milestones': _getMilestonesTemplate(),
    });

    // Add sample sleep logs
    await _addSampleSleepLogs(babyRef.id);

    // Add sample feeding logs
    await _addSampleFeedingLogs(babyRef.id);

    print('✅ Sample user data created');
  }

  /// Add sample sleep logs
  static Future<void> _addSampleSleepLogs(String babyId) async {
    final random = Random();

    for (int i = 0; i < 5; i++) {
      final startTime = DateTime.now().subtract(
        Duration(days: i, hours: random.nextInt(12) + 19),
      );
      final endTime = startTime.add(Duration(hours: random.nextInt(4) + 6));

      await _firestore
          .collection('babies')
          .doc(babyId)
          .collection('sleepLogs')
          .add({
            'startTime': Timestamp.fromDate(startTime),
            'endTime': Timestamp.fromDate(endTime),
            'napOrNight': 'Night',
            'notes': 'Good sleep',
            'parent': 'Mom',
            'createdAt': FieldValue.serverTimestamp(),
          });
    }
  }

  /// Add sample feeding logs
  static Future<void> _addSampleFeedingLogs(String babyId) async {
    final feedTypes = ['Breastfeeding', 'Formula Milk', 'Solid Food'];
    final random = Random();

    for (int i = 0; i < 10; i++) {
      final feedTime = DateTime.now().subtract(Duration(hours: i * 3));

      await _firestore
          .collection('babies')
          .doc(babyId)
          .collection('feedingLogs')
          .add({
            'feedType': feedTypes[random.nextInt(feedTypes.length)],
            'time': Timestamp.fromDate(feedTime),
            'notes': 'Good feeding',
            'parent': 'Mom',
            'babyMonth': 2,
            'createdAt': FieldValue.serverTimestamp(),
          });
    }
  }

  /// Clean up template data
  static Future<void> _cleanupTemplateData(String templateBabyId) async {
    print('🧹 Cleaning up template data...');

    // Delete template shared notes
    final sharedNotesQuery = await _firestore
        .collection('shared_notes')
        .where('babyId', isEqualTo: templateBabyId)
        .get();

    for (final doc in sharedNotesQuery.docs) {
      await doc.reference.delete();
    }

    // Delete template todos
    final todosQuery = await _firestore
        .collection('todos')
        .where('babyId', isEqualTo: templateBabyId)
        .get();

    for (final doc in todosQuery.docs) {
      await doc.reference.delete();
    }

    // Delete template reminders
    final remindersQuery = await _firestore
        .collection('reminders')
        .where('babyId', isEqualTo: templateBabyId)
        .get();

    for (final doc in remindersQuery.docs) {
      await doc.reference.delete();
    }

    // Delete template shopping items
    final shoppingQuery = await _firestore
        .collection('shopping_items')
        .where('babyId', isEqualTo: templateBabyId)
        .get();

    for (final doc in shoppingQuery.docs) {
      await doc.reference.delete();
    }

    // Delete template photos
    final photosQuery = await _firestore
        .collection('photos')
        .where('babyId', isEqualTo: templateBabyId)
        .get();

    for (final doc in photosQuery.docs) {
      await doc.reference.delete();
    }

    // Delete template dad journal
    final journalQuery = await _firestore
        .collection('dad_journal')
        .where('userId', isEqualTo: 'template_dad_1')
        .get();

    for (final doc in journalQuery.docs) {
      await doc.reference.delete();
    }

    print('✅ Template data cleaned up');
  }

  /// Storage structure creation removed - using ImgBB instead of Firebase Storage

  /// Initialize everything in one go
  static Future<void> fullInitialization() async {
    print('🚀 Starting full Firebase initialization...');

    await initializeFirebase();
    // Storage structure creation removed - using ImgBB instead

    print('🎉 Full Firebase initialization completed!');
  }

  /// Check if Firebase is already initialized
  static Future<bool> isInitialized() async {
    try {
      final snapshot = await _firestore.collection('users').limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Reset all data (use with caution!)
  static Future<void> resetAllData() async {
    print('⚠️  RESETTING ALL FIREBASE DATA...');

    final collections = [
      'users',
      'babies',
      'shared_notes',
      'todos',
      'reminders',
      'shopping_items',
      'photos',
      'dad_journal',
    ];

    for (final collection in collections) {
      final snapshot = await _firestore.collection(collection).get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }

    print('✅ All data reset completed');
  }
}
