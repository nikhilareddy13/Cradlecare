import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';

class BabyGuideWidget extends StatefulWidget {
  final String babyId;
  final int month;

  const BabyGuideWidget({super.key, required this.babyId, required this.month});

  @override
  State<BabyGuideWidget> createState() => _BabyGuideWidgetState();
}

class _BabyGuideWidgetState extends State<BabyGuideWidget>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  late TabController _tabController;

  // Data holders
  Map<String, dynamic>? _guideData;
  List<dynamic> _videos = [];
  List<dynamic> _faqs = [];
  List<dynamic> _tips = [];
  List<dynamic> _warnings = [];
  List<dynamic> _emergency = [];
  List<dynamic> _checklist = [];

  // Community Q&A
  final TextEditingController _questionController = TextEditingController();
  List<QueryDocumentSnapshot> _communityPosts = [];

  // Checklist tracking locally for toggle UI
  Map<String, bool> _checklistStatus = {};

  String get _parentName {
    final user = _auth.currentUser;
    return user?.displayName ?? user?.email?.split('@')[0] ?? 'Parent';
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _initializeNotifications();
    _loadGuideData();
    _loadCommunityPosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _initializeNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);
  }

  Future<void> _loadGuideData() async {
    try {
      final doc = await _firestore
          .collection('baby_guides')
          .doc('month_${widget.month}')
          .get();

      Map<String, dynamic>? data;
      if (doc.exists) {
        data = doc.data();
      } else {
        // Use fallback data if Firestore data doesn't exist
        data = _getFallbackGuideData(widget.month);
      }

      setState(() {
        _guideData = data;
        _tips = _guideData?['tips'] ?? [];
        _videos = _guideData?['videos'] ?? [];
        _faqs = _guideData?['faqs'] ?? [];
        _warnings = _guideData?['warnings'] ?? [];
        _emergency = _guideData?['emergency'] ?? [];
        _checklist = _guideData?['checklist'] ?? [];
        _initializeChecklistStatus();
      });
    } catch (e) {
      // If there's an error, use fallback data
      setState(() {
        _guideData = _getFallbackGuideData(widget.month);
        _tips = _guideData?['tips'] ?? [];
        _videos = _guideData?['videos'] ?? [];
        _faqs = _guideData?['faqs'] ?? [];
        _warnings = _guideData?['warnings'] ?? [];
        _emergency = _guideData?['emergency'] ?? [];
        _checklist = _guideData?['checklist'] ?? [];
        _initializeChecklistStatus();
      });
    }
  }

  void _initializeChecklistStatus() {
    _checklistStatus = {};
    for (var item in _checklist) {
      _checklistStatus[item['text']] = item['completed'] ?? false;
    }
  }

  Future<void> _loadCommunityPosts() async {
    try {
      final snapshot = await _firestore
          .collection('baby_handling_community')
          .doc('month_${widget.month}')
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _communityPosts = snapshot.docs;
      });
    } catch (e) {
      // Handle error silently or show empty state
      setState(() {
        _communityPosts = [];
      });
    }
  }

  Map<String, dynamic> _getFallbackGuideData(int month) {
    return {
      'tips': [
        {
          'title': 'Feeding Tips for Month $month',
          'content': month <= 6
              ? 'Breast milk or formula every 2-3 hours. Watch for hunger cues.'
              : 'Continue milk feeds and introduce solid foods gradually.',
        },
        {
          'title': 'Sleep Patterns',
          'content': month <= 3
              ? 'Newborns sleep 14-17 hours per day in short bursts.'
              : 'Longer sleep periods developing. Establish bedtime routine.',
        },
        {
          'title': 'Development Milestones',
          'content': month <= 2
              ? 'Focus on bonding, tummy time, and responding to baby\'s cues.'
              : 'More interaction, smiling, and physical development.',
        },
      ],
      'videos': [
        {
          'title': 'Month $month Development Guide',
          'url': 'https://www.youtube.com/watch?v=baby-month-$month-guide',
          'thumbnail': '',
        },
        {
          'title': 'Feeding Guide for Month $month',
          'url': 'https://www.youtube.com/watch?v=feeding-month-$month',
          'thumbnail': '',
        },
      ],
      'faqs': [
        {
          'question': 'How much should my baby sleep at $month months?',
          'answer': month <= 3
              ? 'Newborns sleep 14-17 hours per day, waking every 2-3 hours to feed.'
              : 'Babies typically sleep 12-15 hours per day with longer stretches at night.',
        },
        {
          'question': 'What developmental milestones should I expect?',
          'answer': month <= 2
              ? 'Focus on feeding, sleeping, and bonding. Some babies start smiling around 6-8 weeks.'
              : 'More alertness, social smiling, better head control, and longer wake periods.',
        },
      ],
      'warnings': [
        {
          'title': 'Safety Reminders',
          'content':
              'Always place baby on back to sleep. Never leave baby unattended on elevated surfaces.',
        },
        {
          'title': 'When to Call Doctor',
          'content':
              'Contact pediatrician for fever, persistent crying, feeding difficulties, or any concerns.',
        },
      ],
      'emergency': [
        {
          'title': 'Emergency Signs',
          'content':
              'Difficulty breathing, blue lips/face, high fever, extreme lethargy, or persistent vomiting.',
        },
      ],
      'checklist': [
        {'text': 'Regular feeding schedule established', 'completed': false},
        {
          'text': 'Tummy time daily (if appropriate for age)',
          'completed': false,
        },
        {'text': 'Pediatrician appointments up to date', 'completed': false},
        {'text': 'Safe sleep environment prepared', 'completed': false},
      ],
    };
  }

  Future<void> _addCommunityQuestion() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;

    await _firestore
        .collection('baby_handling_community')
        .doc('month_${widget.month}')
        .collection('posts')
        .add({
          'question': question,
          'author': _parentName,
          'createdAt': FieldValue.serverTimestamp(),
          'answers': [],
        });

    _questionController.clear();
    _loadCommunityPosts();
  }

  Future<void> _toggleChecklistItem(String text) async {
    final currentStatus = _checklistStatus[text] ?? false;
    setState(() {
      _checklistStatus[text] = !currentStatus;
    });

    // Update firestore checklist status for that item
    // Find checklist item index
    final idx = _checklist.indexWhere((item) => item['text'] == text);
    if (idx != -1) {
      _checklist[idx]['completed'] = !currentStatus;
      await _firestore
          .collection('baby_guides')
          .doc('month_${widget.month}')
          .update({'checklist': _checklist});
    }
  }

  Future<void> _showNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'baby_guide_channel',
      'Baby Guide Notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const platformDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(0, title, body, platformDetails);
  }

  Widget _buildTipsTab() {
    return _tips.isEmpty
        ? const Center(child: Text('No tips available for this month.'))
        : ListView.builder(
            itemCount: _tips.length,
            itemBuilder: (context, index) {
              final tip = _tips[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                    color: Colors.pinkAccent,
                  ),
                  title: Text(tip.toString()),
                ),
              );
            },
          );
  }

  Widget _buildVideosTab() {
    return _videos.isEmpty
        ? const Center(child: Text('No videos available for this month.'))
        : ListView.builder(
            itemCount: _videos.length,
            itemBuilder: (context, index) {
              final video = _videos[index];
              final videoTitle = video['title'] ?? 'Video Tutorial';
              final videoUrl = video['url'] ?? '';

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(
                    Icons.play_circle_fill,
                    color: Colors.pinkAccent,
                  ),
                  title: Text(videoTitle),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.open_in_new,
                      color: Colors.pinkAccent,
                    ),
                    onPressed: () async {
                      if (await canLaunch(videoUrl)) {
                        await launch(videoUrl);
                      }
                    },
                  ),
                ),
              );
            },
          );
  }

  Widget _buildFaqTab() {
    return _faqs.isEmpty
        ? const Center(child: Text('No FAQs available for this month.'))
        : ListView.builder(
            itemCount: _faqs.length,
            itemBuilder: (context, index) {
              final faq = _faqs[index];
              final question = faq['question'] ?? '';
              final answer = faq['answer'] ?? '';

              return ExpansionTile(
                title: Text(
                  question,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(answer),
                  ),
                ],
              );
            },
          );
  }

  Widget _buildEmergencyTab() {
    return _emergency.isEmpty
        ? const Center(child: Text('No emergency tips available.'))
        : ListView.builder(
            itemCount: _emergency.length,
            itemBuilder: (context, index) {
              final tip = _emergency[index];
              return Card(
                margin: const EdgeInsets.all(8),
                color: Colors.red.shade100,
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(tip.toString()),
                ),
              );
            },
          );
  }

  Widget _buildChecklistTab() {
    if (_checklist.isEmpty) {
      return const Center(child: Text('No checklist available.'));
    }

    return ListView(
      children: _checklist.map((item) {
        final text = item['text'] ?? '';
        final completed = _checklistStatus[text] ?? false;

        return CheckboxListTile(
          title: Text(text),
          value: completed,
          activeColor: Colors.pinkAccent,
          onChanged: (val) {
            _toggleChecklistItem(text);
          },
        );
      }).toList(),
    );
  }

  Widget _buildCommunityTab() {
    return Column(
      children: [
        Expanded(
          child: _communityPosts.isEmpty
              ? const Center(
                  child: Text(
                    'No community questions yet. Be the first to ask!',
                  ),
                )
              : ListView.builder(
                  itemCount: _communityPosts.length,
                  itemBuilder: (context, index) {
                    final post = _communityPosts[index];
                    final data = post.data() as Map<String, dynamic>;
                    final question = data['question'] ?? '';
                    final author = data['author'] ?? '';
                    final answers = List<Map<String, dynamic>>.from(
                      data['answers'] ?? [],
                    );

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ExpansionTile(
                        title: Text(
                          question,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Asked by $author'),
                        children: [
                          ...answers.map(
                            (ans) => ListTile(
                              title: Text(ans['answer']),
                              subtitle: Text('By ${ans['author']}'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    decoration: const InputDecoration(
                                      labelText: 'Write your answer...',
                                    ),
                                    onSubmitted: (value) async {
                                      if (value.trim().isEmpty) return;
                                      answers.add({
                                        'answer': value.trim(),
                                        'author': _parentName,
                                        'createdAt':
                                            FieldValue.serverTimestamp(),
                                      });
                                      await _firestore
                                          .collection('baby_handling_community')
                                          .doc('month_${widget.month}')
                                          .collection('posts')
                                          .doc(post.id)
                                          .update({'answers': answers});
                                      _loadCommunityPosts();
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _questionController,
            decoration: InputDecoration(
              labelText: 'Ask a question',
              suffixIcon: IconButton(
                icon: const Icon(Icons.send, color: Colors.pinkAccent),
                onPressed: _addCommunityQuestion,
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _guideData == null
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: Colors.pinkAccent,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.pinkAccent,
                tabs: const [
                  Tab(text: 'Tips'),
                  Tab(text: 'Videos'),
                  Tab(text: 'FAQ'),
                  Tab(text: 'Community'),
                  Tab(text: 'Checklist'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTipsTab(),
                    _buildVideosTab(),
                    _buildFaqTab(),
                    _buildCommunityTab(),
                    _buildChecklistTab(),
                  ],
                ),
              ),
            ],
          );
  }
}
