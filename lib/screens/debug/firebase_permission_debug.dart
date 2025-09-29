import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/firebase_permission_test.dart';

class FirebasePermissionDebugScreen extends StatefulWidget {
  const FirebasePermissionDebugScreen({super.key});

  @override
  State<FirebasePermissionDebugScreen> createState() =>
      _FirebasePermissionDebugScreenState();
}

class _FirebasePermissionDebugScreenState
    extends State<FirebasePermissionDebugScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _familyCode;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        if (userDoc.exists && mounted) {
          setState(() {
            _familyCode = userDoc.data()?['familyCode'];
          });
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Permission Debug'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'User Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('UID: ${user?.uid ?? 'Not authenticated'}'),
                    Text('Email: ${user?.email ?? 'No email'}'),
                    Text(
                      'Display Name: ${user?.displayName ?? 'No display name'}',
                    ),
                    Text('Family Code: ${_familyCode ?? 'No family code'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Firebase Tests',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await FirebasePermissionTest.testFirebasePermissions(
                                  context,
                                );
                                setState(() => _loading = false);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Test Firebase Permissions'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading || _familyCode == null
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await FirebasePermissionTest.initializeSampleData(
                                  context,
                                  _familyCode!,
                                );
                                setState(() => _loading = false);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Initialize Sample Data'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instructions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Test Firebase Permissions to check if you can access your family data',
                    ),
                    Text(
                      '2. Initialize Sample Data to add sample baby reactions',
                    ),
                    Text(
                      '3. Check the console/debug output for detailed error messages',
                    ),
                    Text(
                      '4. If tests fail, check Firebase rules and authentication',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
