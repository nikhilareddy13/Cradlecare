import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'imgbb_storage.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  static User? get currentUser => _auth.currentUser;
  static String get currentUserId => _auth.currentUser?.uid ?? '';

  // Check if user is authenticated
  static bool get isAuthenticated => _auth.currentUser != null;

  // User operations
  static Future<void> createUser({
    required String uid,
    required String email,
    required String phone,
    required String displayName,
    required String role,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'phone': phone,
      'displayName': displayName,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<DocumentSnapshot> getUser(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  // Baby operations
  static Future<String> createBaby({
    required String name,
    required String gender,
    required DateTime birthDate,
    required double birthWeight,
    required double birthHeight,
    required List<String> parents,
  }) async {
    final docRef = await _firestore.collection('babies').add({
      'name': name,
      'gender': gender,
      'birthDate': Timestamp.fromDate(birthDate),
      'birthWeight': birthWeight,
      'birthHeight': birthHeight,
      'parents': parents,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  static Future<DocumentSnapshot> getBaby(String babyId) async {
    return await _firestore.collection('babies').doc(babyId).get();
  }

  static Future<void> updateBaby(
    String babyId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('babies').doc(babyId).update(data);
  }

  // Sleep Log operations
  static Future<void> addSleepLog({
    required String babyId,
    required DateTime startTime,
    required DateTime endTime,
    required String napOrNight,
    required String notes,
    required String parent,
  }) async {
    await _firestore
        .collection('families')
        .doc(babyId)
        .collection('sleep_sessions')
        .add({
          'startTime': Timestamp.fromDate(startTime),
          'endTime': Timestamp.fromDate(endTime),
          'duration': endTime.difference(startTime).inMinutes,
          'quality': napOrNight,
          'location': 'Crib', // Default location
          'notes': notes,
          'loggedBy': parent,
          'loggedByUid': _auth.currentUser?.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  static Stream<QuerySnapshot> getSleepLogs(String babyId) {
    return _firestore
        .collection('families')
        .doc(babyId)
        .collection('sleep_sessions')
        .orderBy('startTime', descending: true)
        .snapshots();
  }

  // Feeding Log operations
  static Future<void> addFeedingLog({
    required String babyId,
    required String feedType,
    required DateTime time,
    required String notes,
    required String parent,
    required int babyMonth,
  }) async {
    await _firestore
        .collection('families')
        .doc(babyId)
        .collection('feeding_logs')
        .add({
          'type': feedType,
          'timestamp': Timestamp.fromDate(time),
          'notes': notes,
          'loggedBy': parent,
          'loggedByName': parent,
          'loggedByUid': _auth.currentUser?.uid,
          'babyMonth': babyMonth,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  static Stream<QuerySnapshot> getFeedingLogs(String babyId) {
    return _firestore
        .collection('families')
        .doc(babyId)
        .collection('feeding_logs')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Medical Records operations
  static Future<void> addMedicalRecord({
    required String babyId,
    required DateTime visitDate,
    required String doctor,
    required String reason,
    required String diagnosis,
    required String medications,
    required String notes,
    List<String> attachments = const [],
  }) async {
    await _firestore
        .collection('babies')
        .doc(babyId)
        .collection('medicalRecords')
        .add({
          'visitDate': Timestamp.fromDate(visitDate),
          'doctor': doctor,
          'reason': reason,
          'diagnosis': diagnosis,
          'medications': medications,
          'notes': notes,
          'attachments': attachments,
          'createdBy': currentUserId,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  static Stream<QuerySnapshot> getMedicalRecords(String babyId) {
    return _firestore
        .collection('babies')
        .doc(babyId)
        .collection('medicalRecords')
        .orderBy('visitDate', descending: true)
        .snapshots();
  }

  // Growth Tracking operations
  static Future<void> updateGrowthData({
    required String babyId,
    required int month,
    required double weight,
    required double height,
    required double headCircumference,
    required String notes,
  }) async {
    await _firestore.collection('babies').doc(babyId).update({
      'growthTracking.$month': {
        'weight': weight,
        'height': height,
        'headCircumference': headCircumference,
        'notes': notes,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    });
  }

  // Shared Notes operations
  static Future<void> addSharedNote({
    required String babyId,
    required String title,
    required String content,
    List<String> tags = const [],
  }) async {
    await _firestore.collection('shared_notes').add({
      'babyId': babyId,
      'title': title,
      'content': content,
      'tags': tags,
      'createdBy': currentUserId,
      'createdAt': FieldValue.serverTimestamp(),
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getSharedNotes(String babyId) {
    return _firestore
        .collection('shared_notes')
        .where('babyId', isEqualTo: babyId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Todo operations
  static Future<void> addTodo({
    required String babyId,
    required String task,
    required String category,
    required String priority,
    required String assignedTo,
    DateTime? dueDate,
  }) async {
    await _firestore.collection('todos').add({
      'babyId': babyId,
      'task': task,
      'category': category,
      'priority': priority,
      'assignedTo': assignedTo,
      'completed': false,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'createdBy': currentUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> updateTodo(
    String todoId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('todos').doc(todoId).update(data);
  }

  static Stream<QuerySnapshot> getTodos(String babyId) {
    return _firestore
        .collection('todos')
        .where('babyId', isEqualTo: babyId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Reminder operations
  static Future<void> addReminder({
    required String babyId,
    required String title,
    required String category,
    required DateTime reminderDate,
  }) async {
    await _firestore.collection('reminders').add({
      'babyId': babyId,
      'title': title,
      'category': category,
      'reminderDate': Timestamp.fromDate(reminderDate),
      'completed': false,
      'createdBy': currentUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getReminders(String babyId) {
    return _firestore
        .collection('reminders')
        .where('babyId', isEqualTo: babyId)
        .orderBy('reminderDate')
        .snapshots();
  }

  // Shopping List operations
  static Future<void> addShoppingItem({
    required String babyId,
    required String name,
    required String quantity,
    required String category,
    required String notes,
    required String assignedTo,
    required bool priority,
    String? link,
  }) async {
    await _firestore.collection('shopping_items').add({
      'babyId': babyId,
      'name': name,
      'quantity': quantity,
      'category': category,
      'notes': notes,
      'link': link,
      'assignedTo': assignedTo,
      'priority': priority,
      'purchased': false,
      'createdBy': currentUserId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getShoppingItems(String babyId) {
    return _firestore
        .collection('shopping_items')
        .where('babyId', isEqualTo: babyId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Photo operations
  static Future<String> uploadPhoto({
    required String babyId,
    required String filePath,
    required int month,
  }) async {
    final fileName =
        'baby_${babyId}_month_${month}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await ImgBBStorage.uploadImage(filePath, fileName);
  }

  static Future<void> addPhoto({
    required String babyId,
    required String imageUrl,
    required String caption,
    required int month,
    List<String> tags = const [],
  }) async {
    await _firestore.collection('photos').add({
      'babyId': babyId,
      'imageUrl': imageUrl,
      'caption': caption,
      'month': month,
      'isFavorite': false,
      'tags': tags,
      'uploadedBy': currentUserId,
      'uploadedAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getPhotos(String babyId, {int? month}) {
    Query query = _firestore
        .collection('photos')
        .where('babyId', isEqualTo: babyId);

    if (month != null) {
      query = query.where('month', isEqualTo: month);
    }

    return query.orderBy('uploadedAt', descending: true).snapshots();
  }

  // Weight Tracker operations (for mothers)
  static Future<void> addWeightEntry({
    required double weight,
    required DateTime date,
    String notes = '',
  }) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('weightTracker')
        .doc('history')
        .collection('entries')
        .add({
          'weight': weight,
          'date': Timestamp.fromDate(date),
          'notes': notes,
        });
  }

  static Future<void> setInitialWeight(double weight) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('weightTracker')
        .doc('initial')
        .set({'initialWeight': weight});
  }

  // Medicine Tracker operations
  static Future<void> addMedicine({
    required String name,
    required String dose,
    required String frequency,
    required DateTime startDate,
    required DateTime endDate,
    required String notes,
  }) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('medications')
        .add({
          'name': name,
          'dose': dose,
          'frequency': frequency,
          'startDate': Timestamp.fromDate(startDate),
          'endDate': Timestamp.fromDate(endDate),
          'notes': notes,
          'takenDates': [],
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // Mood Journal operations
  static Future<void> addMoodEntry({
    required int mood,
    required String note,
  }) async {
    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('mood_journal')
        .add({
          'mood': mood,
          'note': note,
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  // Dad Journal operations
  static Future<void> addDadJournalEntry({
    required String title,
    required String content,
  }) async {
    await _firestore.collection('dad_journal').add({
      'title': title,
      'content': content,
      'userId': currentUserId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  static Stream<QuerySnapshot> getDadJournalEntries() {
    return _firestore
        .collection('dad_journal')
        .where('userId', isEqualTo: currentUserId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
