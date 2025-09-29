// appointment_reminders_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../notifications_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AppointmentReminderPage extends StatefulWidget {
  const AppointmentReminderPage({super.key});

  @override
  State<AppointmentReminderPage> createState() =>
      _AppointmentReminderPageState();
}

class _AppointmentReminderPageState extends State<AppointmentReminderPage> {
  final _formKey = GlobalKey<FormState>();
  final user = FirebaseAuth.instance.currentUser;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _locationUrlController = TextEditingController();
  DateTime? _selectedDateTime;
  String _category = 'Mom';

  List<Map<String, dynamic>> _appointments = [];
  bool _loading = true;

  final List<String> _categories = ['Mom', 'Baby', 'Vaccination'];

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    if (user == null) return;
    setState(() => _loading = true);

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('appointments')
          .orderBy('dateTime')
          .get();

      setState(() {
        _appointments = snapshot.docs.map((doc) {
          return {'id': doc.id, ...doc.data()};
        }).toList();
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading appointments: $e')),
        );
      }
    }
  }

  Future<void> _addAppointment() async {
    if (!_formKey.currentState!.validate() || _selectedDateTime == null) {
      if (_selectedDateTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date and time')),
        );
      }
      return;
    }

    try {
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('appointments')
          .add({
            'title': _titleController.text.trim(),
            'notes': _notesController.text.trim(),
            'locationUrl': _locationUrlController.text.trim(),
            'category': _category,
            'dateTime': _selectedDateTime,
          });

      // Schedule notification (only if appointment is in the future)
      if (_selectedDateTime!.isAfter(DateTime.now())) {
        try {
          await NotificationService.scheduleAppointmentReminder(
            id: docRef.id.hashCode,
            title: 'Appointment Reminder',
            body: 'You have an appointment: ${_titleController.text.trim()}',
            scheduledTime: _selectedDateTime!.subtract(
              const Duration(hours: 1),
            ),
          );
        } catch (notificationError) {
          // Don't block the appointment creation if notification fails
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Appointment saved but notification failed: $notificationError',
                ),
              ),
            );
          }
        }
      }

      _clearForm();
      await _fetchAppointments();
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving appointment: $e')));
      }
    }
  }

  void _clearForm() {
    _titleController.clear();
    _notesController.clear();
    _locationUrlController.clear();
    _category = 'Mom';
    _selectedDateTime = null;
  }

  Future<void> _confirmDeleteAppointment(String id, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteAppointment(id);
    }
  }

  Future<void> _deleteAppointment(String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('appointments')
          .doc(id)
          .delete();

      // Cancel the notification for this appointment
      await NotificationService.cancelReminder(id.hashCode);

      _fetchAppointments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting appointment: $e')),
        );
      }
    }
  }

  void _openFormDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("New Appointment"),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField(
                  value: _category,
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setState(() => _category = val!),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 2,
                ),
                TextFormField(
                  controller: _locationUrlController,
                  decoration: const InputDecoration(labelText: 'Location URL'),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _selectedDateTime == null
                        ? 'Pick Date & Time'
                        : DateFormat(
                            'yyyy-MM-dd – hh:mm a',
                          ).format(_selectedDateTime!),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null && mounted) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        final selectedDateTime = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                          time.hour,
                          time.minute,
                        );

                        // Check if the selected time is in the past
                        if (selectedDateTime.isBefore(DateTime.now())) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Cannot schedule appointments in the past',
                                ),
                              ),
                            );
                          }
                          return;
                        }

                        setState(() => _selectedDateTime = selectedDateTime);
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(onPressed: _addAppointment, child: const Text('Add')),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appt) {
    final dt = (appt['dateTime'] as Timestamp).toDate();
    final now = DateTime.now();
    final isUpcoming = dt.isAfter(now);
    final remaining = dt.difference(now).inHours;

    String timeStatus;
    Color statusColor;

    if (isUpcoming) {
      if (remaining <= 1) {
        timeStatus = "Starting soon!";
        statusColor = Colors.orange;
      } else if (remaining <= 24) {
        timeStatus = "In ${remaining}h";
        statusColor = Colors.green;
      } else {
        final days = dt.difference(now).inDays;
        timeStatus = "In ${days}d";
        statusColor = Colors.blue;
      }
    } else {
      timeStatus = "Past";
      statusColor = Colors.grey;
    }

    return Card(
      color: isUpcoming ? Colors.blue.shade50 : Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          appt['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Category: ${appt['category']}",
                  style: const TextStyle(fontSize: 14),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    timeStatus,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text("Scheduled: ${DateFormat('EEE, MMM d – h:mm a').format(dt)}"),
            if (appt['notes'] != null && appt['notes'].isNotEmpty)
              Text(
                "Notes: ${appt['notes']}",
                style: const TextStyle(fontSize: 13),
              ),
            if (appt['locationUrl'] != null && appt['locationUrl'].isNotEmpty)
              InkWell(
                onTap: () async {
                  try {
                    await launchUrl(Uri.parse(appt['locationUrl']));
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not open location: $e')),
                      );
                    }
                  }
                },
                child: const Text(
                  '📍 Open Location',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () => _confirmDeleteAppointment(appt['id'], appt['title']),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      appBar: AppBar(
        title: const Text('Appointment Reminders'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _openFormDialog),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _appointments.isEmpty
          ? const Center(child: Text('No appointments yet. Tap + to add.'))
          : ListView.builder(
              itemCount: _appointments.length,
              itemBuilder: (_, i) => _buildAppointmentCard(_appointments[i]),
            ),
    );
  }
}
