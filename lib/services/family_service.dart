import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/debug_helper.dart';

class FamilyService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Generate a unique 6-digit family code
  static String _generateFamilyCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  // Create a new family with baby data (can be called by any user during profile setup)
  static Future<String> createFamily({
    required String babyName,
    required DateTime babyDob,
    required String babyGender,
    required String creatorName,
    required String creatorRole,
    String? creatorContact,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      DebugHelper.error('Create family failed', 'User not authenticated');
      throw Exception('User not authenticated');
    }

    DebugHelper.log('Creating family for user: ${user.uid}');
    DebugHelper.log('Baby name: $babyName, Role: $creatorRole');

    // Generate unique family code
    String familyCode;
    bool codeExists = true;

    do {
      familyCode = _generateFamilyCode();
      DebugHelper.log('Generated family code: $familyCode');
      try {
        final existingFamily = await _firestore
            .collection('families')
            .where('familyCode', isEqualTo: familyCode)
            .get();
        codeExists = existingFamily.docs.isNotEmpty;
        if (codeExists) {
          DebugHelper.log('Family code already exists, generating new one...');
        }
      } catch (e) {
        DebugHelper.error('Failed to check existing family codes', e);
        rethrow;
      }
    } while (codeExists);

    // Create family document
    DebugHelper.log('Creating family document with code: $familyCode');
    final familyData = {
      'familyCode': familyCode,
      'babyName': babyName,
      'babyDob': babyDob,
      'babyGender': babyGender,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdBy': user.uid,
      'members': {
        user.uid: {
          'role': creatorRole,
          'name': creatorName,
          'contact': creatorContact,
          'joinedAt': FieldValue.serverTimestamp(),
        },
      },
    };

    try {
      DebugHelper.log('Setting family document...');
      await _firestore.collection('families').doc(familyCode).set(familyData);
      DebugHelper.success('Family document created successfully');

      // Update user document with family code (use set with merge for new users)
      DebugHelper.log('Updating user document with family code...');
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'familyCode': familyCode,
          'role': creatorRole,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        DebugHelper.success('User document updated with family code');
      } catch (e) {
        DebugHelper.error('Failed to update user document in createFamily', e);
        rethrow;
      }

      return familyCode;
    } catch (e) {
      DebugHelper.error('Failed to create family', e);
      rethrow;
    }
  }

  // Join existing family using family code (can be called by any user)
  static Future<bool> joinFamily({
    required String familyCode,
    required String memberName,
    required String memberRole,
    String? memberContact,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Check if family exists
    final familyDoc = await _firestore
        .collection('families')
        .doc(familyCode)
        .get();
    if (!familyDoc.exists) {
      return false; // Family code doesn't exist
    }

    // Add member to family
    await _firestore.collection('families').doc(familyCode).update({
      'members.${user.uid}': {
        'role': memberRole,
        'name': memberName,
        'contact': memberContact,
        'joinedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Update user document with family code (use set with merge for new users)
    await _firestore.collection('users').doc(user.uid).set({
      'familyCode': familyCode,
      'role': memberRole,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return true;
  }

  // Get family data
  static Future<Map<String, dynamic>?> getFamilyData(String familyCode) async {
    final familyDoc = await _firestore
        .collection('families')
        .doc(familyCode)
        .get();
    if (familyDoc.exists) {
      return familyDoc.data();
    }
    return null;
  }

  // Get current user's family data
  static Future<Map<String, dynamic>?> getCurrentUserFamily() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return null;

    final userData = userDoc.data() as Map<String, dynamic>;
    final familyCode = userData['familyCode'];

    if (familyCode == null) return null;

    return await getFamilyData(familyCode);
  }

  // Update baby information (can be called by either parent)
  static Future<void> updateBabyInfo({
    required String familyCode,
    String? babyName,
    DateTime? babyDob,
    String? babyGender,
  }) async {
    final updateData = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (babyName != null) updateData['babyName'] = babyName;
    if (babyDob != null) updateData['babyDob'] = babyDob;
    if (babyGender != null) updateData['babyGender'] = babyGender;

    await _firestore.collection('families').doc(familyCode).update(updateData);
  }

  // Get family members
  static Future<List<Map<String, dynamic>>> getFamilyMembers(
    String familyCode,
  ) async {
    final familyData = await getFamilyData(familyCode);
    if (familyData == null) return [];

    final members = familyData['members'] as Map<String, dynamic>? ?? {};
    return members.entries.map((entry) {
      final memberData = entry.value as Map<String, dynamic>;
      return {'uid': entry.key, ...memberData};
    }).toList();
  }
}
