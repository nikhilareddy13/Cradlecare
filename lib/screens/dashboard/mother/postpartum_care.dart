import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PostpartumCarePage extends StatefulWidget {
  const PostpartumCarePage({super.key});

  @override
  State<PostpartumCarePage> createState() => _PostpartumCarePageState();
}

class _PostpartumCarePageState extends State<PostpartumCarePage>
    with SingleTickerProviderStateMixin {
  // Add your familyId (familyCode) here or pass it as a parameter to the widget
  final String familyId =
      "YOUR_FAMILY_ID_HERE"; // TODO: Replace with actual family code
  DateTime? babyDob;
  int daysSinceDelivery = 0;
  bool isLoading = true;

  final TextEditingController _notesController = TextEditingController();
  bool _notesSaved = false;

  // Checklist item states
  Map<String, bool> checklistState = {
    "Did you eat nourishing meals?": false,
    "Did you take your meds/supplements?": false,
    "Did you drink enough water?": false,
    "Did you rest for 30 mins or more?": false,
    "Did you talk to someone today?": false,
  };

  // Healing tips by week postpartum (expandable)
  final Map<int, List<String>> healingTips = {
    1: [
      "Bleeding and discharge are normal, use pads not tampons.",
      "Rest as much as possible and avoid heavy lifting.",
    ],
    2: [
      "Continue wound care and watch for signs of infection.",
      "Gentle walks can improve circulation.",
    ],
    3: [
      "Pelvic floor exercises can begin if cleared by doctor.",
      "Breastfeeding tips to avoid soreness.",
    ],
    4: [
      "Monitor mood changes, seek support if feeling low.",
      "Increase light activity as energy returns.",
    ],
  };

  // Nutrition tips
  final List<String> nutritionTips = [
    "Eat protein-rich foods to support healing.",
    "Include iron and fiber to avoid constipation.",
    "Stay hydrated with at least 8 cups of water daily.",
    "Avoid caffeine and alcohol during breastfeeding.",
    "Try lactation-boosting foods like oats and almonds.",
  ];

  // Sleep tips
  final List<String> sleepTips = [
    "Sleep when your baby sleeps, even if short naps.",
    "Create a calming bedtime routine.",
    "Limit screen time before bed.",
    "Ask for help from partner/family to get rest.",
  ];

  // Emotional support tips
  final List<String> emotionalSupport = [
    "It's normal to feel overwhelmed sometimes.",
    "Talk to trusted friends or family about your feelings.",
    "Seek professional help if feelings of sadness persist.",
    "Practice deep breathing or meditation daily.",
    "You are not alone — join support groups if possible.",
  ];

  // When to call doctor
  final List<String> doctorSigns = [
    "Heavy bleeding soaking more than one pad per hour.",
    "Fever over 100.4°F (38°C).",
    "Foul-smelling discharge or severe pain.",
    "Redness or swelling at incision site.",
    "Severe headaches or vision changes.",
    "Signs of depression or inability to care for baby.",
  ];

  @override
  void initState() {
    super.initState();
    _ensureUserInFamily();
    _loadBabyDobAndNotesAndChecklist();
  }

  /// Ensures the current user is a member of the family in Firestore
  Future<void> _ensureUserInFamily() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final familyDoc = FirebaseFirestore.instance
        .collection('families')
        .doc(familyId);
    final docSnap = await familyDoc.get();
    if (docSnap.exists) {
      final data = docSnap.data() as Map<String, dynamic>;
      final members = Map<String, dynamic>.from(data['members'] ?? {});
      if (!members.containsKey(user.uid)) {
        members[user.uid] = {'role': 'parent', 'addedAt': Timestamp.now()};
        await familyDoc.update({'members': members});
      }
    } else {
      // Optionally create the family doc if it doesn't exist (for testing)
      await familyDoc.set({
        'createdBy': user.uid,
        'members': {
          user.uid: {'role': 'parent', 'addedAt': Timestamp.now()},
        },
        'createdAt': Timestamp.now(),
      });
    }
  }

  Future<void> _loadBabyDobAndNotesAndChecklist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        setState(() {
          Timestamp dobTimestamp = userDoc['babyDob'];
          babyDob = dobTimestamp.toDate();
          daysSinceDelivery = DateTime.now().difference(babyDob!).inDays;
          if (daysSinceDelivery < 0) daysSinceDelivery = 0;
        });

        final notesDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('postpartumCare')
            .doc('notes')
            .get();

        if (notesDoc.exists) {
          _notesController.text = notesDoc['text'];
        }

        // Load checklist for today
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final checklistDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('postpartumCare')
            .doc('checklist_$today')
            .get();

        if (checklistDoc.exists) {
          Map<String, dynamic> data = checklistDoc.data()!;
          checklistState.forEach((key, _) {
            if (data.containsKey(key)) {
              checklistState[key] = data[key];
            }
          });
        }
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _saveNotes() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('postpartumCare')
          .doc('notes')
          .set({
            'text': _notesController.text.trim(),
            'lastUpdated': Timestamp.now(),
          });

      setState(() {
        _notesSaved = true;
      });

      // Reset after animation
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _notesSaved = false;
        });
      });
    }
  }

  Future<void> _saveChecklist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('postpartumCare')
          .doc('checklist_$today')
          .set(checklistState);
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.pinkAccent,
        ),
      ),
    );
  }

  Widget _buildBulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 18, height: 1.5)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildChecklistItem(String text) {
    return CheckboxListTile(
      title: Text(text, style: const TextStyle(fontSize: 16)),
      value: checklistState[text],
      activeColor: Colors.pinkAccent,
      onChanged: (bool? val) {
        setState(() {
          checklistState[text] = val ?? false;
        });
        _saveChecklist();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int currentWeek = (daysSinceDelivery / 7).ceil();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Postpartum Care"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  // Days since delivery with fade-in animation
                  AnimatedOpacity(
                    opacity: 1,
                    duration: const Duration(seconds: 1),
                    child: Center(
                      child: Text(
                        "📆 Days Since Delivery: $daysSinceDelivery",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Daily Care Checklist
                  _buildSectionTitle("❤️ Daily Care Checklist"),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: checklistState.keys
                            .map(_buildChecklistItem)
                            .toList(),
                      ),
                    ),
                  ),

                  // Healing tips expandable with smooth animation
                  _buildSectionTitle("📌 Healing Tips (Week-wise)"),
                  ...healingTips.entries.map((entry) {
                    bool expanded =
                        entry.key == currentWeek ||
                        entry.key == currentWeek - 1 ||
                        entry.key == currentWeek + 1;
                    return TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 500),
                      tween: Tween(begin: 0, end: expanded ? 1 : 0),
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: ExpansionTile(
                          initiallyExpanded: expanded,
                          title: Text("Week ${entry.key}"),
                          children: [_buildBulletList(entry.value)],
                        ),
                      ),
                    );
                  }),

                  // Nutrition Tips
                  _buildSectionTitle("🍲 Nutrition Tips"),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _buildBulletList(nutritionTips),
                    ),
                  ),

                  // Sleep Tips
                  _buildSectionTitle("💤 Sleep Tips"),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _buildBulletList(sleepTips),
                    ),
                  ),

                  // Emotional Support
                  _buildSectionTitle("🧘 Emotional Support"),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _buildBulletList(emotionalSupport),
                    ),
                  ),

                  // When to Call Doctor
                  _buildSectionTitle("📞 When to Call Doctor"),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _buildBulletList(doctorSigns),
                    ),
                  ),

                  // Save Notes section with animation on save
                  _buildSectionTitle("📖 Save Notes"),
                  TextField(
                    controller: _notesController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText:
                          "Write your self-care notes or feelings here...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.pink[50],
                    ),
                    onChanged: (val) {
                      if (_notesSaved) {
                        setState(() {
                          _notesSaved = false;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _saveNotes,
                    icon: const Icon(Icons.save),
                    label: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: _notesSaved
                          ? const Text(
                              "Saved!",
                              key: ValueKey("saved"),
                              style: TextStyle(color: Colors.white70),
                            )
                          : const Text("Save Notes", key: ValueKey("save")),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
