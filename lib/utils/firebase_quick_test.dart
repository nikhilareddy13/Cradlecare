import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseQuickTest {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Quick test to verify Firebase permissions are working
  static Future<Map<String, bool>> testFirebasePermissions() async {
    final results = <String, bool>{};
    final user = _auth.currentUser;

    if (user == null) {
      if (kDebugMode) print('❌ User not authenticated');
      return {'authenticated': false};
    }

    if (kDebugMode) print('✅ User authenticated: ${user.uid}');
    results['authenticated'] = true;

    // Test 1: Read/Write to users collection
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'testField': 'test_value',
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      results['users_access'] = userDoc.exists;
      if (kDebugMode) print('✅ Users collection access: OK');
    } catch (e) {
      results['users_access'] = false;
      if (kDebugMode) print('❌ Users collection access failed: $e');
    }

    // Test 2: Global collections (shopping_items, todos, etc.)
    try {
      final testDoc = await _firestore.collection('shopping_items').add({
        'name': 'Test Item',
        'babyId': 'test_baby_id',
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('shopping_items').doc(testDoc.id).delete();
      results['global_collections'] = true;
      if (kDebugMode) print('✅ Global collections access: OK');
    } catch (e) {
      results['global_collections'] = false;
      if (kDebugMode) print('❌ Global collections access failed: $e');
    }

    // Test 3: Family collections (if family exists)
    try {
      // Try to read families collection
      final familiesQuery = await _firestore
          .collection('families')
          .where('members.${user.uid}', isEqualTo: true)
          .limit(1)
          .get();

      if (familiesQuery.docs.isNotEmpty) {
        final familyId = familiesQuery.docs.first.id;

        // Test subcollection access
        await _firestore
            .collection('families')
            .doc(familyId)
            .collection('shopping_items')
            .add({
              'name': 'Test Family Item',
              'createdBy': user.uid,
              'createdAt': FieldValue.serverTimestamp(),
            });

        results['family_collections'] = true;
        if (kDebugMode) print('✅ Family collections access: OK');
      } else {
        results['family_collections'] = false;
        if (kDebugMode) print('⚠️ No family found for user');
      }
    } catch (e) {
      results['family_collections'] = false;
      if (kDebugMode) print('❌ Family collections access failed: $e');
    }

    return results;
  }

  /// Create sample data for testing
  static Future<void> createSampleData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Create sample baby reactions
      await _firestore.collection('baby_reactions').add({
        'title': 'Sample Baby Reaction',
        'description': 'This is a test reaction',
        'category': 'Feeding',
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create sample shopping item
      await _firestore.collection('shopping_items').add({
        'name': 'Baby Wipes',
        'category': 'Baby Essentials',
        'babyId': 'sample_baby_id',
        'createdBy': user.uid,
        'purchased': false,
        'priority': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create sample todo
      await _firestore.collection('todos').add({
        'task': 'Sample Todo Task',
        'category': 'Baby Care',
        'babyId': 'sample_baby_id',
        'completed': false,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (kDebugMode) print('✅ Sample data created successfully');
    } catch (e) {
      if (kDebugMode) print('❌ Failed to create sample data: $e');
    }
  }

  /// Fix common permission issues
  static Future<void> fixCommonIssues() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Ensure user document exists
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? 'User',
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (kDebugMode) print('✅ User document updated');
    } catch (e) {
      if (kDebugMode) print('❌ Failed to fix user document: $e');
    }
  }
}
