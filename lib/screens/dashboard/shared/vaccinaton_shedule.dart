import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class VaccinationScheduleWidget extends StatefulWidget {
  final String babyId;

  const VaccinationScheduleWidget({super.key, required this.babyId});

  @override
  State<VaccinationScheduleWidget> createState() =>
      _VaccinationScheduleWidgetState();
}

class _VaccinationScheduleWidgetState extends State<VaccinationScheduleWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  final List<Map<String, dynamic>> predefinedVaccines = [
    {
      'name': 'BCG',
      'ageInWeeks': 0,
      'info': 'Protects against tuberculosis.',
      'sideEffects': 'Mild fever, swelling at injection site',
    },
    {
      'name': 'Hepatitis B (1st dose)',
      'ageInWeeks': 0,
      'info': 'Prevents Hepatitis B infection.',
      'sideEffects': 'Mild fever, soreness at injection site',
    },
    {
      'name': 'DTP (1st dose)',
      'ageInWeeks': 6,
      'info': 'Protects against diphtheria, tetanus, and pertussis.',
      'sideEffects': 'Fever, crying, drowsiness',
    },
    {
      'name': 'Polio (1st dose)',
      'ageInWeeks': 6,
      'info': 'Protects against polio virus.',
      'sideEffects': 'Mild fever, fussiness',
    },
    {
      'name': 'Hepatitis B (2nd dose)',
      'ageInWeeks': 10,
      'info': 'Second dose of Hepatitis B vaccine.',
      'sideEffects': 'Mild fever, soreness at injection site',
    },
    {
      'name': 'DTP (2nd dose)',
      'ageInWeeks': 10,
      'info': 'Second dose of DTP vaccine.',
      'sideEffects': 'Fever, crying, drowsiness',
    },
    {
      'name': 'Polio (2nd dose)',
      'ageInWeeks': 10,
      'info': 'Second dose of polio vaccine.',
      'sideEffects': 'Mild fever, fussiness',
    },
    {
      'name': 'DTP (3rd dose)',
      'ageInWeeks': 14,
      'info': 'Third dose of DTP vaccine.',
      'sideEffects': 'Fever, crying, drowsiness',
    },
    {
      'name': 'Polio (3rd dose)',
      'ageInWeeks': 14,
      'info': 'Third dose of polio vaccine.',
      'sideEffects': 'Mild fever, fussiness',
    },
    {
      'name': 'Hepatitis B (3rd dose)',
      'ageInWeeks': 24,
      'info': 'Third dose of Hepatitis B vaccine.',
      'sideEffects': 'Mild fever, soreness at injection site',
    },
    {
      'name': 'MMR (1st dose)',
      'ageInWeeks': 52,
      'info': 'Protects against measles, mumps, and rubella.',
      'sideEffects': 'Mild fever, rash, swelling',
    },
  ];

  Future<void> _markVaccine(String vaccineId, {bool completed = true}) async {
    try {
      setState(() => _isLoading = true);
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('vaccination_schedule')
          .doc(vaccineId)
          .set({
            'completed': completed,
            'completedDate': completed
                ? Timestamp.fromDate(DateTime.now())
                : null,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              completed
                  ? 'Vaccination marked as completed!'
                  : 'Vaccination unmarked',
            ),
            backgroundColor: completed ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating vaccination: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addCustomVaccine(
    String name,
    DateTime scheduledDate,
    String info,
  ) async {
    try {
      setState(() => _isLoading = true);
      final doc = _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('vaccination_schedule')
          .doc();

      await doc.set({
        'name': name,
        'scheduledDate': scheduledDate,
        'info': info,
        'isCustom': true,
        'completed': false,
        'addedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Custom vaccine added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding custom vaccine: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddCustomVaccineDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController infoController = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Custom Vaccine'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Vaccine Name',
                    hintText: 'e.g., COVID-19',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: infoController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Vaccine Information',
                    hintText: 'Description, purpose, etc.',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedDate == null
                            ? 'No date selected'
                            : DateFormat('dd MMM yyyy').format(selectedDate!),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (pickedDate != null) {
                          setState(() => selectedDate = pickedDate);
                        }
                      },
                      child: const Text('Select Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty && selectedDate != null) {
                  await _addCustomVaccine(
                    nameController.text,
                    selectedDate!,
                    infoController.text,
                  );
                  if (mounted) {
                    Navigator.pop(ctx);
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccineCard(
    String vaccineId,
    Map<String, dynamic> vaccine,
    Map<String, dynamic>? savedData,
    int babyAgeInWeeks,
  ) {
    final isCompleted = savedData?['completed'] ?? false;
    final completedDate = savedData?['completedDate'] != null
        ? DateFormat.yMMMd().format(
            (savedData!['completedDate'] as Timestamp).toDate(),
          )
        : null;

    final bool isCustom = vaccine['isCustom'] == true;

    // Determine selectability
    bool isSelectable;
    if (isCustom) {
      DateTime? scheduled;
      final sd = vaccine['scheduledDate'];
      if (sd is Timestamp) {
        scheduled = sd.toDate();
      } else if (sd is DateTime) {
        scheduled = sd;
      }
      isSelectable = scheduled == null
          ? true
          : !DateTime.now().isBefore(
              DateTime(scheduled.year, scheduled.month, scheduled.day),
            );
    } else {
      isSelectable = babyAgeInWeeks >= (vaccine['ageInWeeks'] ?? 0);
    }

    // Subtitle text
    String subtitleText;
    if (isCompleted) {
      subtitleText = 'Completed on $completedDate';
    } else if (isCustom) {
      final sd = vaccine['scheduledDate'];
      DateTime? scheduled;
      if (sd is Timestamp) scheduled = sd.toDate();
      if (sd is DateTime) scheduled = sd;
      subtitleText = scheduled != null
          ? 'Scheduled: ${DateFormat("dd MMM yyyy").format(scheduled)}'
          : 'Custom';
    } else {
      subtitleText = 'Age: ${vaccine['ageInWeeks']} weeks';
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      child: ExpansionTile(
        title: Text(
          vaccine['name'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isCompleted ? Colors.green : Colors.black,
          ),
        ),
        subtitle: Text(
          subtitleText,
          style: TextStyle(
            color: isCompleted ? Colors.green : Colors.grey[600],
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted
                ? Colors.green
                : (isSelectable ? Colors.grey : Colors.grey.shade300),
          ),
          onPressed: isSelectable
              ? () => _markVaccine(vaccineId, completed: !isCompleted)
              : null,
          tooltip: isSelectable ? null : 'This vaccine is scheduled for later.',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Information:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(vaccine['info'] ?? 'No information available'),
                const SizedBox(height: 8),
                if (vaccine['sideEffects'] != null) ...[
                  const Text(
                    'Common Side Effects:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(vaccine['sideEffects']),
                ],
                if (isCustom) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Custom Vaccine',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<int> _getBabyAgeInWeeks() async {
    try {
      // Try to read from families/{babyId}
      final doc = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final dynamic dobField =
            data['babyDob'] ?? data['dob'] ?? data['dateOfBirth'];
        if (dobField is Timestamp) {
          final dob = dobField.toDate();
          final days = DateTime.now().difference(dob).inDays;
          return days < 0 ? 0 : days ~/ 7;
        } else if (dobField is DateTime) {
          final days = DateTime.now().difference(dobField).inDays;
          return days < 0 ? 0 : days ~/ 7;
        }
      }
    } catch (_) {}
    // Fallback to 0 weeks if not found
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _getBabyAgeInWeeks(),
      builder: (context, snapshot) {
        final babyAgeInWeeks = snapshot.data ?? 0;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Vaccination Schedule',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: _showAddCustomVaccineDialog,
                    icon: const Icon(Icons.add),
                    tooltip: 'Add Custom Vaccine',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isLoading) const LinearProgressIndicator(),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('families')
                    .doc(widget.babyId)
                    .collection('vaccination_schedule')
                    .snapshots(),
                builder: (ctx, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData) {
                    return const SizedBox.shrink();
                  }

                  final savedVaccines = {
                    for (var doc in snapshot.data!.docs)
                      doc.id: doc.data() as Map<String, dynamic>,
                  };

                  // Get custom vaccines with proper fields
                  final customVaccines = snapshot.data!.docs
                      .where(
                        (doc) =>
                            (doc.data() as Map<String, dynamic>)['isCustom'] ==
                            true,
                      )
                      .map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return {
                          'id': doc.id,
                          'name': data['name'] ?? 'Custom',
                          'info': data['info'] ?? '',
                          'isCustom': true,
                          'scheduledDate': data['scheduledDate'],
                        };
                      })
                      .toList();

                  final completedCount = savedVaccines.values
                      .where((v) => v['completed'] == true)
                      .length;
                  final totalCount =
                      predefinedVaccines.length + customVaccines.length;
                  final completionPercentage = totalCount > 0
                      ? (completedCount / totalCount * 100).round()
                      : 0;

                  return Column(
                    children: [
                      // Progress indicator
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vaccination Progress',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: completionPercentage / 100,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$completedCount of $totalCount completed ($completionPercentage%)',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Predefined vaccines
                      ...predefinedVaccines.map(
                        (v) => _buildVaccineCard(
                          v['name'],
                          v,
                          savedVaccines[v['name']],
                          babyAgeInWeeks,
                        ),
                      ),
                      // Custom vaccines
                      ...customVaccines.map(
                        (v) => _buildVaccineCard(
                          v['id'],
                          v,
                          savedVaccines[v['id']],
                          babyAgeInWeeks,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
