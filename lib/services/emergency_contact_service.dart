import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmergencyContact {
  final String id;
  final String name;
  final String phoneNumber;
  final String relationship;
  final bool isPrimary;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.relationship,
    this.isPrimary = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'relationship': relationship,
      'isPrimary': isPrimary,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      relationship: map['relationship'] ?? '',
      isPrimary: map['isPrimary'] ?? false,
    );
  }
}

class EmergencyContactService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String get _userId => _auth.currentUser?.uid ?? '';

  static CollectionReference get _emergencyContactsCollection => _firestore
      .collection('users')
      .doc(_userId)
      .collection('emergencyContacts');

  // Add emergency contact
  static Future<void> addEmergencyContact(EmergencyContact contact) async {
    if (_userId.isEmpty) throw Exception('User not authenticated');

    await _emergencyContactsCollection.doc(contact.id).set(contact.toMap());
  }

  // Get all emergency contacts
  static Future<List<EmergencyContact>> getEmergencyContacts() async {
    if (_userId.isEmpty) return [];

    try {
      final querySnapshot = await _emergencyContactsCollection
          .orderBy('isPrimary', descending: true)
          .orderBy('createdAt', descending: false)
          .get();

      return querySnapshot.docs
          .map(
            (doc) =>
                EmergencyContact.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      print('Error fetching emergency contacts: $e');
      return [];
    }
  }

  // Update emergency contact
  static Future<void> updateEmergencyContact(EmergencyContact contact) async {
    if (_userId.isEmpty) throw Exception('User not authenticated');

    await _emergencyContactsCollection.doc(contact.id).update(contact.toMap());
  }

  // Delete emergency contact
  static Future<void> deleteEmergencyContact(String contactId) async {
    if (_userId.isEmpty) throw Exception('User not authenticated');

    await _emergencyContactsCollection.doc(contactId).delete();
  }

  // Set primary contact
  static Future<void> setPrimaryContact(String contactId) async {
    if (_userId.isEmpty) throw Exception('User not authenticated');

    final batch = _firestore.batch();

    // First, remove primary status from all contacts
    final allContacts = await _emergencyContactsCollection.get();
    for (var doc in allContacts.docs) {
      batch.update(doc.reference, {'isPrimary': false});
    }

    // Then set the selected contact as primary
    batch.update(_emergencyContactsCollection.doc(contactId), {
      'isPrimary': true,
    });

    await batch.commit();
  }

  // Get primary contact
  static Future<EmergencyContact?> getPrimaryContact() async {
    if (_userId.isEmpty) return null;

    try {
      final querySnapshot = await _emergencyContactsCollection
          .where('isPrimary', isEqualTo: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return EmergencyContact.fromMap(
          querySnapshot.docs.first.data() as Map<String, dynamic>,
        );
      }
      return null;
    } catch (e) {
      print('Error fetching primary contact: $e');
      return null;
    }
  }
}
