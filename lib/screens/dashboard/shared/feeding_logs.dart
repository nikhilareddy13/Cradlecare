import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedingLogsWidget extends StatefulWidget {
  final String babyId;
  final int? month; // optional context
  const FeedingLogsWidget({super.key, required this.babyId, this.month});

  @override
  State<FeedingLogsWidget> createState() => _FeedingLogsWidgetState();
}

class _FeedingLogsWidgetState extends State<FeedingLogsWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _noteController = TextEditingController();
  String _selectedFeedType = 'Breastfeeding';
  DateTime _selectedDateTime = DateTime.now();
  String? _selectedAmount;
  bool _isLoading = false;

  late final List<String> _feedTypes; // built per month

  List<String> _buildFeedTypes() {
    final m = (widget.month ?? 6).clamp(1, 12);
    if (m < 6) {
      return ['Breastfeeding', 'Formula Milk'];
    }
    return [
      'Breastfeeding',
      'Formula Milk',
      'Solid Food',
      'Snacks',
      'Water',
      'Juice',
    ];
  }

  final List<String> _amounts = [
    '30ml',
    '60ml',
    '90ml',
    '120ml',
    '150ml',
    '180ml',
    '210ml',
    '240ml',
    'Small portion',
    'Medium portion',
    'Large portion',
  ];

  Future<void> _logFeeding() async {
    if (_selectedAmount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an amount')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _auth.currentUser;
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('feeding_logs')
          .add({
            'type': _selectedFeedType,
            'amount': _selectedAmount,
            'dateTime': _selectedDateTime,
            'note': _noteController.text.trim(),
            'loggedBy': user?.displayName ?? 'Parent',
            'timestamp': FieldValue.serverTimestamp(),
          });

      _noteController.clear();
      setState(() {
        _selectedDateTime = DateTime.now();
        _selectedAmount = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feeding logged successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error logging feeding: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _feedTypes = _buildFeedTypes();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Feeding Type Selection
          const Text(
            'Select Feeding Type:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _feedTypes
                .map(
                  (type) => ChoiceChip(
                    label: Text(type),
                    selected: _selectedFeedType == type,
                    onSelected: (_) {
                      setState(() {
                        _selectedFeedType = type;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),

          // Amount Selection
          const Text(
            'Select Amount:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedAmount,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Select amount',
            ),
            items: _amounts
                .map(
                  (amount) =>
                      DropdownMenuItem(value: amount, child: Text(amount)),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedAmount = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Notes
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Add a note (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 16),

          // Date/Time Selection
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Time: ${DateFormat('MMM dd, hh:mm a').format(_selectedDateTime)}',
                style: const TextStyle(fontSize: 16),
              ),
              TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDateTime,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 30),
                    ),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
                    );
                    if (time != null) {
                      setState(() {
                        _selectedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  }
                },
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Log Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _logFeeding,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: Text(_isLoading ? 'Logging...' : 'Log Feeding'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Feeding History
          const Text(
            'Recent Feeding History:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 400, // Fixed height instead of Expanded
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('families')
                  .doc(widget.babyId)
                  .collection('feeding_logs')
                  .orderBy('dateTime', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No feeding logs yet.\nStart by logging your first feeding!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final dateTime = (data['dateTime'] as Timestamp).toDate();

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Icon(
                            _getIconForFeedType(data['type']),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          '${data['type']} - ${data['amount']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat(
                                'MMM dd, yyyy - hh:mm a',
                              ).format(dateTime),
                            ),
                            if (data['note'] != null &&
                                data['note'].toString().isNotEmpty)
                              Text(
                                data['note'],
                                style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteFeedingLog(docs[index].id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForFeedType(String type) {
    switch (type) {
      case 'Breastfeeding':
        return Icons.child_care;
      case 'Formula Milk':
        return Icons.local_drink;
      case 'Solid Food':
        return Icons.restaurant;
      case 'Snacks':
        return Icons.cookie;
      case 'Water':
        return Icons.water_drop;
      case 'Juice':
        return Icons.local_cafe;
      default:
        return Icons.fastfood;
    }
  }

  Future<void> _deleteFeedingLog(String docId) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('feeding_logs')
          .doc(docId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Feeding log deleted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting log: $e')));
      }
    }
  }
}
