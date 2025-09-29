import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../notifications_service.dart';

class RemindersWidget extends StatefulWidget {
  final String babyId;

  const RemindersWidget({super.key, required this.babyId});

  @override
  State<RemindersWidget> createState() => _RemindersWidgetState();
}

class _RemindersWidgetState extends State<RemindersWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _reminderController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedCategory = 'General';
  bool _isRecurring = false;
  String _recurringType = 'Daily';

  final List<String> _categories = [
    'General',
    'Feeding',
    'Medicine',
    'Appointment',
    'Playtime',
    'Sleep',
    'Diaper Change',
    'Bath Time',
    'Other',
  ];

  final List<String> _recurringTypes = ['Daily', 'Weekly', 'Monthly'];

  @override
  void initState() {
    super.initState();
  }

  String get _currentUserName =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@')[0] ??
      'Parent';

  Future<void> _addReminder() async {
    if (_reminderController.text.trim().isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('reminders')
          .add({
            'title': _reminderController.text.trim(),
            'category': _selectedCategory,
            'dateTime': Timestamp.fromDate(_selectedDate!),
            'isRecurring': _isRecurring,
            'recurringType': _isRecurring ? _recurringType : null,
            'createdBy': _currentUserName,
            'createdByUid': _auth.currentUser?.uid,
            'createdAt': FieldValue.serverTimestamp(),
            'completed': false,
          });

      // Schedule local notification
      await NotificationService.scheduleNotification(
        title: 'Baby Reminder',
        body: _reminderController.text.trim(),
        scheduledDate: _selectedDate!,
      );

      _resetForm();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding reminder: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleReminderCompletion(
    String reminderId,
    bool completed,
  ) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('reminders')
          .doc(reminderId)
          .update({
            'completed': !completed,
            'completedAt': !completed ? FieldValue.serverTimestamp() : null,
            'completedBy': !completed ? _currentUserName : null,
          });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating reminder: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteReminder(String reminderId) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('reminders')
          .doc(reminderId)
          .delete();

      // Cancel the notification
      await NotificationService.cancelReminder(reminderId.hashCode);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder deleted!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting reminder: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetForm() {
    _reminderController.clear();
    _selectedDate = null;
    _selectedCategory = 'General';
    _isRecurring = false;
    _recurringType = 'Daily';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Add Reminder Form
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Reminder',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Reminder Title
                TextField(
                  controller: _reminderController,
                  decoration: const InputDecoration(
                    labelText: 'Reminder Title',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.alarm),
                  ),
                ),
                const SizedBox(height: 12),

                // Category and Date Row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (date != null && mounted) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null && mounted) {
                              setState(() {
                                _selectedDate = DateTime(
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
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedDate != null
                                      ? DateFormat(
                                          'MMM dd, yyyy HH:mm',
                                        ).format(_selectedDate!)
                                      : 'Select Date & Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Recurring Options
                CheckboxListTile(
                  title: const Text('Recurring Reminder'),
                  value: _isRecurring,
                  onChanged: (value) {
                    setState(() {
                      _isRecurring = value ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                if (_isRecurring)
                  DropdownButtonFormField<String>(
                    value: _recurringType,
                    decoration: const InputDecoration(
                      labelText: 'Recurring Type',
                      border: OutlineInputBorder(),
                    ),
                    items: _recurringTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _recurringType = value!;
                      });
                    },
                  ),

                const SizedBox(height: 16),

                // Add Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addReminder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Add Reminder'),
                  ),
                ),
              ],
            ),
          ),

          // Reminders List
          SizedBox(
            height: 400, // Fixed height instead of Expanded
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('families')
                  .doc(widget.babyId)
                  .collection('reminders')
                  .orderBy('dateTime', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final reminders = snapshot.data!.docs;

                if (reminders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.alarm_off,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No reminders set',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first reminder above',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  );
                }

                // Separate upcoming and past reminders
                final now = DateTime.now();
                final upcomingReminders = <DocumentSnapshot>[];
                final pastReminders = <DocumentSnapshot>[];

                for (final reminder in reminders) {
                  final data = reminder.data() as Map<String, dynamic>;
                  final dateTime = (data['dateTime'] as Timestamp).toDate();
                  if (dateTime.isAfter(now)) {
                    upcomingReminders.add(reminder);
                  } else {
                    pastReminders.add(reminder);
                  }
                }

                return ListView(
                  children: [
                    if (upcomingReminders.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Upcoming Reminders',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.pinkAccent,
                          ),
                        ),
                      ),
                      ...upcomingReminders.map(
                        (reminder) => _buildReminderCard(reminder, false),
                      ),
                    ],
                    if (pastReminders.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Past Reminders',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      ...pastReminders.map(
                        (reminder) => _buildReminderCard(reminder, true),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(DocumentSnapshot reminder, bool isPast) {
    final data = reminder.data() as Map<String, dynamic>;
    final title = data['title'] ?? '';
    final category = data['category'] ?? '';
    final dateTime = (data['dateTime'] as Timestamp).toDate();
    final isRecurring = data['isRecurring'] ?? false;
    final recurringType = data['recurringType'] ?? '';
    final completed = data['completed'] ?? false;
    final createdBy = data['createdBy'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPast ? Colors.grey : _getCategoryColor(category),
          child: Icon(
            _getCategoryIcon(category),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
            color: isPast ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$category • ${DateFormat('MMM dd, yyyy HH:mm').format(dateTime)}',
            ),
            if (isRecurring) Text('Recurring: $recurringType'),
            if (createdBy.isNotEmpty) Text('Created by: $createdBy'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isPast)
              IconButton(
                icon: Icon(
                  completed ? Icons.check_circle : Icons.check_circle_outline,
                  color: completed ? Colors.green : Colors.grey,
                ),
                onPressed: () =>
                    _toggleReminderCompletion(reminder.id, completed),
              ),
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: const Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteConfirmation(reminder.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Feeding':
        return Icons.restaurant;
      case 'Medicine':
        return Icons.medication;
      case 'Appointment':
        return Icons.event;
      case 'Playtime':
        return Icons.toys;
      case 'Sleep':
        return Icons.bedtime;
      case 'Diaper Change':
        return Icons.baby_changing_station;
      case 'Bath Time':
        return Icons.bathtub;
      default:
        return Icons.alarm;
    }
  }

  void _showDeleteConfirmation(String reminderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: const Text('Are you sure you want to delete this reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteReminder(reminderId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Feeding':
        return Colors.orange;
      case 'Medicine':
        return Colors.red;
      case 'Appointment':
        return Colors.blue;
      case 'Playtime':
        return Colors.green;
      case 'Sleep':
        return Colors.purple;
      case 'Diaper Change':
        return Colors.brown;
      case 'Bath Time':
        return Colors.cyan;
      default:
        return Colors.pinkAccent;
    }
  }

  @override
  void dispose() {
    _reminderController.dispose();
    super.dispose();
  }
}
