import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirebasePermissionTest {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<void> testFirebasePermissions(BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) {
      _showMessage(context, 'Error: User not authenticated');
      return;
    }

    // Get user's family code
    String? familyCode;
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        familyCode = userDoc.data()?['familyCode'];
      }
    } catch (e) {
      _showMessage(context, 'Error getting user data: $e');
      return;
    }

    if (familyCode == null) {
      _showMessage(context, 'Error: No family code found for user');
      return;
    }

    // Test family access
    try {
      final familyDoc = await _firestore
          .collection('families')
          .doc(familyCode)
          .get();
      if (familyDoc.exists) {
        _showMessage(context, 'Success: Can access family data');
      } else {
        _showMessage(context, 'Error: Family document does not exist');
        return;
      }
    } catch (e) {
      _showMessage(context, 'Error accessing family: $e');
      return;
    }

    // Test subcollection access
    final testCollections = [
      'shopping_items',
      'photos',
      'medical_records',
      'feeding_logs',
      'bathing_history',
      'user_preferences',
    ];

    for (final collection in testCollections) {
      try {
        await _firestore
            .collection('families')
            .doc(familyCode)
            .collection(collection)
            .limit(1)
            .get();
        _showMessage(context, 'Success: Can access $collection');
      } catch (e) {
        _showMessage(context, 'Error accessing $collection: $e');
      }
    }

    // Test write permissions
    try {
      await _firestore
          .collection('families')
          .doc(familyCode)
          .collection('test_permissions')
          .add({
            'test': true,
            'timestamp': FieldValue.serverTimestamp(),
            'userId': user.uid,
          });
      _showMessage(context, 'Success: Can write to family collections');

      // Clean up test document
      final testDocs = await _firestore
          .collection('families')
          .doc(familyCode)
          .collection('test_permissions')
          .where('userId', isEqualTo: user.uid)
          .get();

      for (final doc in testDocs.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      _showMessage(context, 'Error writing to family collections: $e');
    }
  }

  static Future<void> initializeSampleData(
    BuildContext context,
    String familyCode,
  ) async {
    try {
      // Add sample baby reactions
      final reactionsRef = _firestore.collection('baby_reactions');

      final sampleReactions = [
        {
          'title': 'Baby is Crying Continuously',
          'category': 'Behavior',
          'summary': 'Your baby has been crying for more than 10 minutes',
          'detailed_solution':
              'Check if baby is hungry, needs diaper change, is too hot/cold, or needs comfort. Try swaddling, gentle rocking, or white noise.',
          'emergency': false,
          'mediaUrls': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'title': 'Baby Refuses to Feed',
          'category': 'Feeding',
          'summary': 'Baby is turning away from bottle or breast',
          'detailed_solution':
              'Check if baby is actually hungry, try different feeding positions, ensure milk temperature is appropriate, or consult pediatrician if persistent.',
          'emergency': false,
          'mediaUrls': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'title': 'Baby Has Fever',
          'category': 'Health',
          'summary': 'Baby\'s temperature is above normal',
          'detailed_solution':
              'Monitor temperature regularly, keep baby hydrated, dress lightly, contact pediatrician if fever persists or baby shows other symptoms.',
          'emergency': true,
          'mediaUrls': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      for (final reaction in sampleReactions) {
        await reactionsRef.add(reaction);
      }

      _showMessage(context, 'Sample data initialized successfully!');
    } catch (e) {
      _showMessage(context, 'Error initializing sample data: $e');
    }
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
    print('Firebase Test: $message');
  }
}
