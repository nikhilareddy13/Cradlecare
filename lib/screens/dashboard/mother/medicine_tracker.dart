import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../notifications_service.dart'; // Import your NotificationsService

class Medicine {
  String id;
  String name;
  String dose;
  String frequency; // e.g. "Daily", "Twice a day"
  DateTime startDate;
  DateTime endDate;
  String notes;
  List<DateTime> takenDates;

  Medicine({
    required this.id,
    required this.name,
    required this.dose,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.notes,
    required this.takenDates,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dose': dose,
      'frequency': frequency,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'notes': notes,
      'takenDates': takenDates.map((d) => Timestamp.fromDate(d)).toList(),
    };
  }

  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      id: id,
      name: map['name'] ?? '',
      dose: map['dose'] ?? '',
      frequency: map['frequency'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      notes: map['notes'] ?? '',
      takenDates:
          (map['takenDates'] as List<dynamic>?)
              ?.map((ts) => (ts as Timestamp).toDate())
              .toList() ??
          [],
    );
  }
}

class MedicineTrackerPage extends StatefulWidget {
  const MedicineTrackerPage({super.key});

  @override
  State<MedicineTrackerPage> createState() => _MedicineTrackerPageState();
}

class _MedicineTrackerPageState extends State<MedicineTrackerPage> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _doseController = TextEditingController();
  final TextEditingController _frequencyController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  List<Medicine> _medicines = [];
  bool _loading = true;

  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _fetchMedicines();
  }

  Future<void> _fetchMedicines() async {
    if (user == null) return;
    setState(() => _loading = true);
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('medicines')
          .orderBy('startDate', descending: false)
          .get();

      final meds = querySnapshot.docs
          .map((doc) => Medicine.fromMap(doc.id, doc.data()))
          .toList();

      setState(() {
        _medicines = meds;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load medicines: $e')));
      }
    }
  }

  // Scheduling notifications for medicine reminders
  Future<void> scheduleMedicineNotifications(Medicine med) async {
    try {
      final start = med.startDate;
      final end = med.endDate;
      final now = DateTime.now();

      if (end.isBefore(now)) return; // medicine finished

      final firstReminderDate = now.isAfter(start) ? now : start;
      final scheduledTime = DateTime(
        firstReminderDate.year,
        firstReminderDate.month,
        firstReminderDate.day,
        8, // 8 AM reminder time (can be customized later)
        0,
      );

      final notificationId = med.id.hashCode;

      await NotificationService.scheduleMedicineReminder(
        id: notificationId,
        title: 'Medicine Reminder',
        body: 'Time to take your medicine: ${med.name}',
        scheduledTime: scheduledTime,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to schedule reminder: $e')),
        );
      }
    }
  }

  Future<void> _addOrUpdateMedicine({Medicine? existing}) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final med = Medicine(
        id: existing?.id ?? '',
        name: _nameController.text.trim(),
        dose: _doseController.text.trim(),
        frequency: _frequencyController.text.trim(),
        startDate: _startDate ?? DateTime.now(),
        endDate: _endDate ?? DateTime.now().add(const Duration(days: 30)),
        notes: _notesController.text.trim(),
        takenDates: existing?.takenDates ?? [],
      );

      final collection = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('medicines');

      if (existing != null) {
        await collection.doc(existing.id).set(med.toMap());
      } else {
        final newDoc = await collection.add(med.toMap());
        med.id = newDoc.id;
      }

      // Schedule notification here
      await scheduleMedicineNotifications(med);

      _clearForm();
      await _fetchMedicines();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save medicine: $e')));
      }
    }
  }

  void _clearForm() {
    _nameController.clear();
    _doseController.clear();
    _frequencyController.clear();
    _notesController.clear();
    _startDate = null;
    _endDate = null;
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final initialDate = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? DateTime.now().add(const Duration(days: 30)));
    final firstDate = DateTime(2020);
    final lastDate = DateTime.now().add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  // Mark dose as taken for today
  Future<void> _markDoseTaken(Medicine med) async {
    try {
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);

      if (!med.takenDates.any((d) => isSameDate(d, todayDate))) {
        med.takenDates.add(todayDate);
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('medicines')
            .doc(med.id)
            .update({
              'takenDates': med.takenDates
                  .map((d) => Timestamp.fromDate(d))
                  .toList(),
            });
        _fetchMedicines();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark dose as taken: $e')),
        );
      }
    }
  }

  // Helper to compare dates ignoring time
  bool isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // Calculate adherence % for medicine
  double calculateAdherence(Medicine med) {
    final totalDays = med.endDate.difference(med.startDate).inDays + 1;
    final takenCount = med.takenDates.length;
    if (totalDays <= 0) return 0;
    return (takenCount / totalDays) * 100;
  }

  Future<void> _confirmDelete(Medicine med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Medicine?'),
        content: Text('Are you sure you want to delete "${med.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('medicines')
            .doc(med.id)
            .delete();

        // Cancel notification for this medicine
        await NotificationService.cancelReminder(med.id.hashCode);

        _fetchMedicines();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete medicine: $e')),
          );
        }
      }
    }
  }

  void _openAddEditDialog({Medicine? existing}) {
    if (existing != null) {
      _nameController.text = existing.name;
      _doseController.text = existing.dose;
      _frequencyController.text = existing.frequency;
      _notesController.text = existing.notes;
      _startDate = existing.startDate;
      _endDate = existing.endDate;
    } else {
      _clearForm();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Add Medicine' : 'Edit Medicine'),
        content: SizedBox(
          height: 400,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name',
                    ),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Enter medicine name'
                        : null,
                  ),
                  TextFormField(
                    controller: _doseController,
                    decoration: const InputDecoration(
                      labelText: 'Dose (e.g., 500mg, 1 pill)',
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Enter dose' : null,
                  ),
                  TextFormField(
                    controller: _frequencyController,
                    decoration: const InputDecoration(
                      labelText: 'Frequency (e.g., Daily, Twice a day)',
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Enter frequency' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Start Date: ${_startDate != null ? DateFormat('yyyy-MM-dd').format(_startDate!) : 'Not set'}',
                        ),
                      ),
                      TextButton(
                        onPressed: () => _pickDate(context, true),
                        child: const Text('Select'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'End Date: ${_endDate != null ? DateFormat('yyyy-MM-dd').format(_endDate!) : 'Not set'}',
                        ),
                      ),
                      TextButton(
                        onPressed: () => _pickDate(context, false),
                        child: const Text('Select'),
                      ),
                    ],
                  ),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Instructions',
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearForm();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _addOrUpdateMedicine(existing: existing),
            child: Text(existing == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineCard(Medicine med) {
    final adherence = calculateAdherence(med);
    final today = DateTime.now();
    final isActive =
        today.isAfter(med.startDate.subtract(const Duration(days: 1))) &&
        today.isBefore(med.endDate.add(const Duration(days: 1)));

    final takenToday = med.takenDates.any((d) => isSameDate(d, today));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              med.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent,
              ),
            ),
            const SizedBox(height: 6),
            Text('Dose: ${med.dose}', style: const TextStyle(fontSize: 16)),
            Text(
              'Frequency: ${med.frequency}',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Duration: ${DateFormat('yyyy-MM-dd').format(med.startDate)} to ${DateFormat('yyyy-MM-dd').format(med.endDate)}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            if (med.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Notes: ${med.notes}',
                style: const TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: adherence / 100,
              color: Colors.pinkAccent,
              backgroundColor: Colors.pinkAccent.withValues(alpha: 0.2),
              minHeight: 8,
            ),
            const SizedBox(height: 4),
            Text('Adherence: ${adherence.toStringAsFixed(1)}%'),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  icon: Icon(
                    takenToday
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                  ),
                  label: Text(takenToday ? 'Dose Taken' : 'Mark Dose Taken'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: takenToday
                        ? Colors.green
                        : Colors.pinkAccent,
                  ),
                  onPressed: takenToday ? null : () => _markDoseTaken(med),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                  onPressed: () => _openAddEditDialog(existing: med),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => _confirmDelete(med),
                ),
              ],
            ),
            if (!isActive)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Medication period ended.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Tracker'),
        backgroundColor: Colors.pinkAccent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEditDialog(),
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _medicines.isEmpty
          ? const Center(child: Text('No medicines added yet. Tap + to add.'))
          : RefreshIndicator(
              onRefresh: _fetchMedicines,
              child: ListView.builder(
                itemCount: _medicines.length,
                itemBuilder: (_, i) => _buildMedicineCard(_medicines[i]),
              ),
            ),
    );
  }
}
