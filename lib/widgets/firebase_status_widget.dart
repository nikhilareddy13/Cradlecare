import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import '../services/firebase_initializer.dart';

class FirebaseStatusWidget extends StatefulWidget {
  const FirebaseStatusWidget({super.key});

  @override
  State<FirebaseStatusWidget> createState() => _FirebaseStatusWidgetState();
}

class _FirebaseStatusWidgetState extends State<FirebaseStatusWidget> {
  bool _isChecking = true;
  final Map<String, bool> _collectionStatus = {};
  String _currentUser = 'Not logged in';

  final List<String> _collections = [
    'users',
    'babies',
    'shared_notes',
    'todos',
    'reminders',
    'shopping_items',
    'photos',
    'dad_journal',
  ];

  @override
  void initState() {
    super.initState();
    _checkFirebaseStatus();
  }

  Future<void> _checkFirebaseStatus() async {
    setState(() {
      _isChecking = true;
    });

    try {
      // Check current user
      final user = FirebaseAuth.instance.currentUser;
      _currentUser = user?.email ?? user?.phoneNumber ?? 'Not logged in';

      // Check each collection
      final firestore = FirebaseFirestore.instance;
      for (final collection in _collections) {
        try {
          final snapshot = await firestore
              .collection(collection)
              .limit(1)
              .get();
          _collectionStatus[collection] = snapshot.docs.isNotEmpty;
        } catch (e) {
          _collectionStatus[collection] = false;
        }
      }
    } catch (e) {
      debugPrint('Error checking Firebase status: $e');
    }

    setState(() {
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_done, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Firebase Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_isChecking)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    onPressed: _checkFirebaseStatus,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh status',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Current user
            Row(
              children: [
                const Icon(Icons.person, size: 20),
                const SizedBox(width: 8),
                Text('User: $_currentUser'),
              ],
            ),
            const SizedBox(height: 16),

            // Collections status
            Text(
              'Collections Status:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),

            if (_isChecking)
              const Center(child: CircularProgressIndicator())
            else
              Column(
                children: _collections.map((collection) {
                  final hasData = _collectionStatus[collection] ?? false;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Icon(
                          hasData ? Icons.check_circle : Icons.cancel,
                          color: hasData ? Colors.green : Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(collection),
                        const Spacer(),
                        Text(
                          hasData ? 'Ready' : 'Empty',
                          style: TextStyle(
                            color: hasData ? Colors.green : Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 16),

            // Actions
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isChecking
                      ? null
                      : () async {
                          try {
                            await FirebaseInitializer.fullInitialization();
                            await _checkFirebaseStatus();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Firebase initialized!'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.rocket_launch),
                  label: const Text('Initialize'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isChecking
                      ? null
                      : () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirm Reset'),
                              content: const Text(
                                'This will delete all data. Continue?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Reset'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            try {
                              await FirebaseInitializer.resetAllData();
                              await _checkFirebaseStatus();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Data reset!')),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            }
                          }
                        },
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
