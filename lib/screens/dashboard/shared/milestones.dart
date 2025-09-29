import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GrowthMilestonesWidget extends StatefulWidget {
  final String babyId;

  const GrowthMilestonesWidget({super.key, required this.babyId});

  @override
  State<GrowthMilestonesWidget> createState() => _GrowthMilestonesWidgetState();
}

class _GrowthMilestonesWidgetState extends State<GrowthMilestonesWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Categories of milestones
  final List<String> _categories = [
    'All',
    'Motor Skills',
    'Language',
    'Social',
    'Cognitive',
  ];
  String _selectedCategory = 'All';

  // For adding/editing custom milestone
  bool _isAddingCustom = false;
  final _customTitleController = TextEditingController();
  final _customDescriptionController = TextEditingController();

  // For editing notes on milestone
  final _notesController = TextEditingController();

  // Get logged-in parent name or fallback
  String get _parentName {
    final user = _auth.currentUser;
    return user?.displayName ?? user?.email?.split('@')[0] ?? 'Parent';
  }

  @override
  void dispose() {
    _customTitleController.dispose();
    _customDescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _toggleAchieved(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    final currentlyAchieved = data['achieved'] as bool? ?? false;

    await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('milestones')
        .doc(doc.id)
        .update({
          'achieved': !currentlyAchieved,
          'achievedDate': !currentlyAchieved
              ? FieldValue.serverTimestamp()
              : null,
          'updatedBy': _parentName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> _editNotes(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    _notesController.text = data['notes'] ?? '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Notes: ${data['title']}'),
        content: TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Add notes or observations...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore
                  .collection('families')
                  .doc(widget.babyId)
                  .collection('milestones')
                  .doc(doc.id)
                  .update({
                    'notes': _notesController.text.trim(),
                    'updatedBy': _parentName,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCustomMilestone() async {
    if (_customTitleController.text.trim().isEmpty) return;

    await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('milestones')
        .add({
          'title': _customTitleController.text.trim(),
          'description': _customDescriptionController.text.trim(),
          'category': 'Custom',
          'achieved': false,
          'notes': '',
          'createdBy': _parentName,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedBy': _parentName,
          'updatedAt': FieldValue.serverTimestamp(),
        });

    setState(() {
      _isAddingCustom = false;
      _customTitleController.clear();
      _customDescriptionController.clear();
    });
  }

  Widget _buildMilestoneCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final achieved = data['achieved'] as bool? ?? false;
    final title = data['title'] ?? 'Untitled';
    final description = data['description'] ?? '';
    final notes = data['notes'] ?? '';
    final updatedBy = data['updatedBy'] ?? '';
    final Timestamp? achievedDateTs = data['achievedDate'] as Timestamp?;
    final achievedDate = achievedDateTs?.toDate();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: achieved ? Colors.green : Colors.grey.shade300,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        initiallyExpanded: achieved,
        leading: Icon(
          achieved ? Icons.check_circle : Icons.radio_button_unchecked,
          color: achieved ? Colors.green : Colors.grey,
          size: 32,
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          if (achievedDate != null)
            Text(
              'Achieved on: ${DateFormat('dd MMM yyyy').format(achievedDate)}',
              style: TextStyle(color: Colors.green.shade700),
            ),
          if (notes.isNotEmpty) Text('Notes: $notes'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _toggleAchieved(doc),
                icon: Icon(achieved ? Icons.undo : Icons.check),
                label: Text(achieved ? 'Mark Not Achieved' : 'Mark Achieved'),
              ),
              const SizedBox(width: 12),
              if (achieved)
                TextButton.icon(
                  onPressed: () => _editNotes(doc),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Notes'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(AsyncSnapshot<QuerySnapshot> snapshot) {
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Container();

    final milestones = snapshot.data!.docs;
    final filtered = _selectedCategory == 'All'
        ? milestones
        : milestones.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['category'] ?? '') == _selectedCategory;
          }).toList();

    if (filtered.isEmpty) return Container();

    final total = filtered.length;
    final completed = filtered.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return (data['achieved'] ?? false) == true;
    }).length;

    final percent = (completed / total);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: percent,
            minHeight: 12,
            color: Colors.green,
            backgroundColor: Colors.grey.shade300,
          ),
          const SizedBox(height: 6),
          Text(
            '${(percent * 100).toStringAsFixed(1)}% milestones achieved in $_selectedCategory',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('milestones')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading milestones: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final milestones = snapshot.data!.docs;

        final filteredMilestones = _selectedCategory == 'All'
            ? milestones
            : milestones.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return (data['category'] ?? '') == _selectedCategory;
              }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: _categories.map((cat) {
                  final selected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      },
                      selectedColor: Colors.green.shade200,
                      backgroundColor: Colors.grey.shade200,
                    ),
                  );
                }).toList(),
              ),
            ),

            // Progress bar
            _buildProgressBar(snapshot),

            Expanded(
              child: filteredMilestones.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'No milestones found in "$_selectedCategory".',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredMilestones.length,
                      itemBuilder: (context, index) =>
                          _buildMilestoneCard(filteredMilestones[index]),
                    ),
            ),

            // Add custom milestone button & form
            if (_isAddingCustom)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Card(
                  color: Colors.green.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _customTitleController,
                          decoration: const InputDecoration(
                            labelText: 'Milestone Title',
                          ),
                        ),
                        TextField(
                          controller: _customDescriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isAddingCustom = false;
                                  _customTitleController.clear();
                                  _customDescriptionController.clear();
                                });
                              },
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                await _addCustomMilestone();
                              },
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Custom Milestone'),
                  onPressed: () {
                    setState(() {
                      _isAddingCustom = true;
                    });
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class MilestonesWidget extends StatelessWidget {
  final String babyId;

  const MilestonesWidget({super.key, required this.babyId});

  @override
  Widget build(BuildContext context) {
    return GrowthMilestonesWidget(babyId: babyId);
  }
}
