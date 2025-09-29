import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class DiaperChanges extends StatefulWidget {
  final String babyId;
  final String parentName;

  const DiaperChanges({
    super.key,
    required this.babyId,
    required this.parentName,
  });

  @override
  State<DiaperChanges> createState() => _DiaperChangesState();
}

class _DiaperChangesState extends State<DiaperChanges> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _filterType = 'All';

  Future<void> _addLogEntry(String type, String note) async {
    final logEntry = {
      'timestamp': FieldValue.serverTimestamp(),
      'type': type,
      'note': note,
      'parent': widget.parentName,
    };
    await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('diaperChanges')
        .add(logEntry);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _diaperLogsStream() {
    if (_filterType == 'All') {
      return _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('diaperChanges')
          .orderBy('timestamp', descending: true)
          .snapshots();
    } else {
      return _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('diaperChanges')
          .where('type', isEqualTo: _filterType)
          .orderBy('timestamp', descending: true)
          .snapshots();
    }
  }

  Duration? _timeSinceLastChange(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return null;
    final ts = docs.first.data()['timestamp'] as Timestamp?;
    if (ts == null) return null;
    return DateTime.now().difference(ts.toDate());
  }

  Color _getAlertColor(Duration? duration) {
    if (duration == null) return Colors.green.shade100;
    if (duration.inHours >= 6) return Colors.red.shade100;
    if (duration.inHours >= 4) return Colors.orange.shade100;
    return Colors.green.shade100;
  }

  String _getAlertMessage(Duration? duration) {
    if (duration == null) return 'No diaper changes logged yet.';
    if (duration.inHours >= 6) {
      return '⚠️ It\'s been over 6 hours since the last diaper change!';
    }
    if (duration.inHours >= 4) {
      return '⏰ More than 4 hours since last diaper change.';
    }
    return '👍 Diaper recently changed.';
  }

  void _showAddLogDialog() {
    String selectedType = 'Pee';
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Log Diaper Change'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Change Type'),
                items: const [
                  DropdownMenuItem(value: 'Pee', child: Text('💧 Pee')),
                  DropdownMenuItem(value: 'Poop', child: Text('💩 Poop')),
                  DropdownMenuItem(value: 'Both', child: Text('💧+💩 Both')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() {
                      selectedType = val;
                    });
                  }
                },
              ),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Color, rash, etc.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _addLogEntry(selectedType, noteController.text.trim());
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutorial() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🍼 Diaper Changing Tutorial',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          SizedBox(height: 6),
          Text(
            '1. Gather all supplies before starting (diaper, wipes, cream).',
          ),
          Text('2. Lay the baby on a safe, flat surface.'),
          Text('3. Undo the dirty diaper, gently clean baby’s bottom.'),
          Text('4. Check skin for any rash or irritation.'),
          Text('5. Apply diaper cream if needed.'),
          Text('6. Place the clean diaper and secure snugly.'),
          Text('7. Dispose of the dirty diaper properly and wash your hands.'),
          const SizedBox(height: 12),
          Center(
            child: ElevatedButton.icon(
              onPressed: () async {
                const url =
                    'https://www.youtube.com/watch?v=QwqgkU5pY7A'; // Real diaper changing tutorial
                final uri = Uri.parse(url);
                try {
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not open tutorial video'),
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error opening tutorial: $e')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.play_circle_fill),
              label: const Text('Watch Video Tutorial'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLogDialog,
        backgroundColor: Colors.teal,
        tooltip: 'Log Diaper Change',
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _diaperLogsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          final alertColor = _getAlertColor(_timeSinceLastChange(docs));
          final alertMsg = _getAlertMessage(_timeSinceLastChange(docs));

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTutorial(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: alertColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    alertMsg,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: alertColor.computeLuminance() > 0.5
                          ? Colors.black
                          : Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  children: ['All', 'Pee', 'Poop', 'Both'].map((type) {
                    return ChoiceChip(
                      label: Text(type),
                      selected: _filterType == type,
                      onSelected: (selected) {
                        setState(() {
                          _filterType = type;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (docs.isEmpty)
                  const Center(child: Text('No diaper changes logged yet.'))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final ts = data['timestamp'] as Timestamp?;
                      final timeFormatted = ts != null
                          ? DateFormat(
                              'dd MMM yyyy, hh:mm a',
                            ).format(ts.toDate())
                          : 'Loading...';
                      String emoji = '❓';
                      switch (data['type']) {
                        case 'Pee':
                          emoji = '💧';
                          break;
                        case 'Poop':
                          emoji = '💩';
                          break;
                        case 'Both':
                          emoji = '💧+💩';
                          break;
                      }
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: Text(
                            emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          title: Text('${data['type']} by ${data['parent']}'),
                          subtitle: Text(
                            data['note'] != null &&
                                    (data['note'] as String).isNotEmpty
                                ? data['note']
                                : 'No notes',
                          ),
                          trailing: Text(timeFormatted),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DiaperChangingWidget extends StatelessWidget {
  final String babyId;
  final String parentName;

  const DiaperChangingWidget({
    super.key,
    required this.babyId,
    required this.parentName,
  });

  @override
  Widget build(BuildContext context) {
    return DiaperChanges(babyId: babyId, parentName: parentName);
  }
}
