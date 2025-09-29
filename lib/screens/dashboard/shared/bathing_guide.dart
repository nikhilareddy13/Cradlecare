import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class BathingGuideWidget extends StatefulWidget {
  final String babyId;
  final int selectedMonth;

  const BathingGuideWidget({
    super.key,
    required this.babyId,
    required this.selectedMonth,
  });

  @override
  State<BathingGuideWidget> createState() => _BathingGuideWidgetState();
}

class _BathingGuideWidgetState extends State<BathingGuideWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final TextEditingController _storyController = TextEditingController();
  final TextEditingController _moodNoteController = TextEditingController();

  String? _selectedMood;
  List<String> moods = ['Happy', 'Fussy', 'Sleepy', 'Calm'];

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);
  }

  Future<void> _scheduleReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'bathing_reminder_channel',
      'Bathing Reminders',
      channelDescription: 'Reminders to bathe your baby',
      importance: Importance.max,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.showDailyAtTime(
      0,
      'Bathing Reminder',
      'Time to bathe your baby! 🛁',
      Time(19, 0, 0), // 7:00 PM daily reminder, can be changed to user input
      notificationDetails,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bathing reminder set for 7:00 PM daily')),
    );
  }

  Future<void> _saveMoodAndNote() async {
    if (_selectedMood == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a mood')));
      return;
    }

    await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('bathing_history')
        .add({
          'month': widget.selectedMonth,
          'mood': _selectedMood,
          'note': _moodNoteController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
        });

    setState(() {
      _selectedMood = null;
      _moodNoteController.clear();
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Mood and note saved')));
  }

  Future<void> _submitStory() async {
    final text = _storyController.text.trim();
    if (text.isEmpty) return;

    await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('bathing_stories')
        .add({
          'month': widget.selectedMonth,
          'story': text,
          'timestamp': FieldValue.serverTimestamp(),
        });

    _storyController.clear();
    Navigator.of(context).pop();
  }

  Map<String, dynamic> _getFallbackBathingData(int month) {
    final Map<int, Map<String, dynamic>> monthlyData = {
      0: {
        'tips':
            'For newborns (0-1 month):\n• Bath 2-3 times per week\n• Use lukewarm water (37°C)\n• Support head and neck\n• Keep baths short (5-10 minutes)\n• Use mild, fragrance-free baby soap',
        'warnings':
            '⚠️ Never leave baby alone\n⚠️ Check water temperature with elbow\n⚠️ Keep room warm\n⚠️ Have towels ready',
        'videoUrl': 'https://www.youtube.com/watch?v=newborn-bathing-guide',
        'products': [
          {
            'name': 'Baby Bath Tub',
            'image': '',
            'link': 'https://www.amazon.com/baby-bath-tub/s?k=baby+bath+tub',
          },
          {
            'name': 'Baby Soap',
            'image': '',
            'link': 'https://www.amazon.com/baby-soap/s?k=baby+soap',
          },
        ],
        'faq': [
          {
            'question': 'How often should I bathe my newborn?',
            'answer': '2-3 times per week is sufficient for newborns.',
          },
          {
            'question': 'What temperature should the water be?',
            'answer': 'Around 37°C (98.6°F) - test with your elbow.',
          },
        ],
      },
      1: {
        'tips':
            'For 1-2 month old babies:\n• Continue 2-3 baths per week\n• Baby may enjoy bath time more\n• Use gentle circular motions\n• Start introducing bath toys\n• Pat dry, don\'t rub',
        'warnings':
            '⚠️ Still need full support\n⚠️ Watch for skin reactions\n⚠️ Keep baths short\n⚠️ Maintain warm environment',
        'videoUrl': 'https://www.youtube.com/watch?v=1-2-month-bathing',
        'products': [
          {
            'name': 'Soft Washcloths',
            'image': '',
            'link':
                'https://www.amazon.com/baby-washcloths/s?k=baby+washcloths',
          },
          {
            'name': 'Hooded Towels',
            'image': '',
            'link':
                'https://www.amazon.com/hooded-baby-towels/s?k=hooded+baby+towels',
          },
        ],
        'faq': [
          {
            'question': 'Can I use regular soap?',
            'answer': 'No, use only mild, baby-specific products.',
          },
          {
            'question': 'What if my baby cries during bath?',
            'answer': 'Keep it short and ensure water is warm enough.',
          },
        ],
      },
      3: {
        'tips':
            'For 3-4 month old babies:\n• Can bathe every other day\n• Baby may start splashing\n• Use bath seat for support\n• Introduce more bath toys\n• Wash hair gently',
        'warnings':
            '⚠️ Never rely only on bath seat\n⚠️ Check toy safety\n⚠️ Prevent slipping\n⚠️ Watch for overheating',
        'videoUrl': 'https://www.youtube.com/watch?v=3-4-month-bathing',
        'products': [
          {
            'name': 'Bath Seat',
            'image': '',
            'link': 'https://www.amazon.com/baby-bath-seat/s?k=baby+bath+seat',
          },
          {
            'name': 'Bath Toys',
            'image': '',
            'link': 'https://www.amazon.com/baby-bath-toys/s?k=baby+bath+toys',
          },
        ],
        'faq': [
          {
            'question': 'Is a bath seat safe?',
            'answer':
                'Yes, but never leave baby unattended even with a bath seat.',
          },
          {
            'question': 'How much water should I use?',
            'answer': 'Just enough to cover baby\'s legs when sitting.',
          },
        ],
      },
      6: {
        'tips':
            'For 6+ month old babies:\n• Daily baths are fine\n• Baby can sit with support\n• More interactive play time\n• Start teaching water safety\n• Use non-slip mats',
        'warnings':
            '⚠️ Constant supervision needed\n⚠️ Use non-slip surfaces\n⚠️ Check water depth\n⚠️ Secure all bath products',
        'videoUrl': 'https://www.youtube.com/watch?v=6-month-plus-bathing',
        'products': [
          {
            'name': 'Non-slip Mat',
            'image': '',
            'link':
                'https://www.amazon.com/bath-non-slip-mat/s?k=bath+non+slip+mat',
          },
          {
            'name': 'Bath Crayons',
            'image': '',
            'link': 'https://www.amazon.com/bath-crayons/s?k=bath+crayons',
          },
        ],
        'faq': [
          {
            'question': 'Can my baby take baths daily now?',
            'answer': 'Yes, daily baths are fine for older babies.',
          },
          {
            'question': 'What toys are safe for bath time?',
            'answer': 'Soft, mold-resistant toys without small parts.',
          },
        ],
      },
    };

    // Return data for the specific month, or default to 6+ months data
    return monthlyData[month] ?? monthlyData[6]!;
  }

  void _showAddStoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Your Bathing Tip/Story'),
        content: TextField(
          controller: _storyController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Write your tip or story here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(onPressed: _submitStory, child: const Text('Submit')),
        ],
      ),
    );
  }

  Widget _buildTipsSection(Map<String, dynamic>? data) {
    // If no data from Firestore, use fallback data based on month
    if (data == null) {
      data = _getFallbackBathingData(widget.selectedMonth);
    }

    final tips = data['tips'] as String? ?? '';
    final warnings = data['warnings'] as String? ?? '';
    final videoUrl = data['videoUrl'] as String? ?? '';
    final products =
        (data['products'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        [];
    final faq =
        (data['faq'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tips.isNotEmpty) ...[
          const Text(
            'Bathing Tips:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(tips),
          const SizedBox(height: 12),
        ],
        if (warnings.isNotEmpty) ...[
          const Text(
            'Safety Warnings:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.redAccent,
            ),
          ),
          Text(warnings),
          const SizedBox(height: 12),
        ],
        if (videoUrl.isNotEmpty) ...[
          const Text(
            'Video Tutorial:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_circle_fill),
            label: const Text('Watch Video'),
            onPressed: () async {
              final uri = Uri.tryParse(videoUrl);
              if (uri != null && await canLaunchUrl(uri)) {
                await launchUrl(uri);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cannot open video')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
        ],
        if (products.isNotEmpty) ...[
          const Text(
            'Recommended Products:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                return GestureDetector(
                  onTap: () async {
                    final link = product['link'] ?? '';
                    final url = Uri.tryParse(link);
                    // Only allow valid http/https links
                    if (url != null && (url.isScheme('http') || url.isScheme('https')) && await canLaunchUrl(url)) {
                      await launchUrl(url);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Invalid or missing product link: $link')),
                      );
                    }
                  },
                  child: Container(
                    width: 120,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.pinkAccent),
                      color: Colors.pink.shade50,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: (product['image'] != null && product['image'].toString().isNotEmpty)
                              ? Image.network(
                                  product['image'],
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                    Icons.broken_image,
                                    size: 40,
                                    color: Colors.pinkAccent,
                                  ),
                                )
                              : const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 40,
                                  color: Colors.pinkAccent,
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product['name'] ?? 'Product',
                          style: const TextStyle(fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (faq.isNotEmpty) ...[
          const Text(
            'FAQ:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          ...faq.map((item) {
            final question = item['question'] ?? '';
            final answer = item['answer'] ?? '';
            return ExpansionTile(
              title: Text(question),
              children: [
                Padding(padding: const EdgeInsets.all(8), child: Text(answer)),
              ],
            );
          }),
          const SizedBox(height: 12),
        ],
        ElevatedButton.icon(
          icon: const Icon(Icons.alarm),
          label: const Text('Set Daily Bathing Reminder (7 PM)'),
          onPressed: _scheduleReminder,
        ),
      ],
    );
  }

  Widget _buildMoodTrackerSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Track Baby Mood After Bath',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Wrap(
              spacing: 10,
              children: moods.map((m) {
                final isSelected = _selectedMood == m;
                return ChoiceChip(
                  label: Text(m),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedMood = m),
                  selectedColor: Colors.pinkAccent,
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _moodNoteController,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: _saveMoodAndNote,
                child: const Text('Save Mood & Notes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBathingHistory() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('bathing_history')
          .where('month', isEqualTo: widget.selectedMonth)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text('No bathing history yet.');

        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final mood = data['mood'] ?? '';
            final note = data['note'] ?? '';
            final time = (data['timestamp'] as Timestamp?)?.toDate();
            final formattedTime = time != null
                ? DateFormat('dd MMM yyyy, hh:mm a').format(time)
                : '';
            return ListTile(
              leading: Icon(
                mood == 'Happy'
                    ? Icons.sentiment_satisfied
                    : mood == 'Fussy'
                    ? Icons.sentiment_dissatisfied
                    : mood == 'Sleepy'
                    ? Icons.hotel
                    : Icons.sentiment_neutral,
                color: Colors.pinkAccent,
              ),
              title: Text('Mood: $mood'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.isNotEmpty) Text('Note: $note'),
                  if (formattedTime.isNotEmpty) Text('On $formattedTime'),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCommunityStories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Community Tips & Stories',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.add_comment),
          label: const Text('Share Your Tip/Story'),
          onPressed: _showAddStoryDialog,
        ),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('families')
              .doc(widget.babyId)
              .collection('bathing_stories')
              .where('month', isEqualTo: widget.selectedMonth)
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) return const Text('No stories shared yet.');
            return ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: docs.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                final story = data['story'] ?? '';
                final time = (data['timestamp'] as Timestamp?)?.toDate();
                final formattedTime = time != null
                    ? DateFormat('dd MMM yyyy, hh:mm a').format(time)
                    : '';
                return ListTile(
                  leading: const Icon(Icons.comment, color: Colors.pinkAccent),
                  title: Text(story),
                  subtitle: formattedTime.isNotEmpty
                      ? Text('Shared on $formattedTime')
                      : null,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmergencyInfo() {
    return Card(
      color: Colors.red.shade100,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.warning, color: Colors.red),
        title: const Text('Emergency Info'),
        subtitle: const Text(
          'In case of slips, allergic reactions or other emergencies during bath time:\n'
          '- Stay calm\n'
          '- Remove baby from water immediately\n'
          '- Call emergency services if needed\n'
          '- Seek medical advice\n'
          '- Keep a first aid kit handy',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore
          .collection('bathing_guides')
          .doc('month_${widget.selectedMonth}')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTipsSection(data),
              const SizedBox(height: 20),
              _buildMoodTrackerSection(),
              const SizedBox(height: 20),
              const Text(
                'Bathing History',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              _buildBathingHistory(),
              const SizedBox(height: 20),
              _buildCommunityStories(),
              const SizedBox(height: 20),
              _buildEmergencyInfo(),
            ],
          ),
        );
      },
    );
  }
}
