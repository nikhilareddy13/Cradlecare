import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DadLearningHubPage extends StatefulWidget {
  const DadLearningHubPage({super.key});

  @override
  State<DadLearningHubPage> createState() => _DadLearningHubPageState();
}

class _DadLearningHubPageState extends State<DadLearningHubPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sample data - in a real app, this would come from Firebase
  final List<Map<String, dynamic>> _quickReads = [
    {
      'id': '1',
      'title': 'Understanding Baby Sleep Cycles',
      'category': 'Sleep Routines',
      'readTime': '5 min read',
      'difficulty': 'Beginner',
      'content': '''
Babies have different sleep patterns than adults. Understanding these patterns can help you support better sleep for your little one.

**Key Points:**
• Newborns sleep 14-17 hours per day in short bursts
• Sleep cycles are shorter (50-60 minutes vs adult 90 minutes)
• REM sleep is more prominent in babies
• Sleep patterns mature around 3-4 months

**Tips for Better Sleep:**
1. Create a consistent bedtime routine
2. Watch for sleep cues (yawning, rubbing eyes)
3. Keep the room dark and cool
4. Use white noise to mask household sounds
5. Be patient - sleep training takes time

Remember: Every baby is different. What works for one may not work for another.
      ''',
      'icon': Icons.bedtime,
      'color': Colors.indigo,
      'completed': false,
    },
    {
      'id': '2',
      'title': 'Calming a Crying Baby',
      'category': 'Calming Techniques',
      'readTime': '4 min read',
      'difficulty': 'Beginner',
      'content': '''
Crying is your baby's primary way of communicating. Here are proven techniques to help calm your little one.

**The 5 S's Method:**
1. **Swaddle** - Wrap baby snugly in a blanket
2. **Side/Stomach** - Hold baby on their side or stomach (never for sleeping)
3. **Shush** - Make shushing sounds near baby's ear
4. **Swing** - Gentle rhythmic movement
5. **Suck** - Offer pacifier or clean finger

**Other Calming Techniques:**
• Skin-to-skin contact
• Gentle massage
• Change of scenery
• Check basic needs (hunger, diaper, temperature)
• Take breaks when you feel overwhelmed

**When to Seek Help:**
If crying is excessive (more than 3 hours daily for 3+ days), consult your pediatrician about possible colic.
      ''',
      'icon': Icons.child_care,
      'color': Colors.teal,
      'completed': false,
    },
    {
      'id': '3',
      'title': 'Supporting Your Partner',
      'category': 'Supporting Mom',
      'readTime': '6 min read',
      'difficulty': 'Intermediate',
      'content': '''
Supporting your partner during the postpartum period is crucial for the whole family's wellbeing.

**Physical Support:**
• Take night shifts when possible
• Help with household chores
• Prepare meals and snacks
• Handle diaper changes
• Give mom time to rest and shower

**Emotional Support:**
• Listen without trying to "fix" everything
• Validate her feelings and experiences
• Encourage her to talk about her day
• Be patient with mood changes
• Celebrate small victories together

**Practical Support:**
• Learn baby care tasks (feeding, bathing, soothing)
• Take initiative with household management
• Handle visitors and phone calls
• Research and make appointments
• Create a support network

**Warning Signs to Watch For:**
• Persistent sadness or anxiety
• Loss of interest in activities
• Difficulty bonding with baby
• Thoughts of self-harm

If you notice these signs, encourage professional help immediately.
      ''',
      'icon': Icons.favorite,
      'color': Colors.pink,
      'completed': false,
    },
    {
      'id': '4',
      'title': 'Baby Care Basics for Dads',
      'category': 'Baby Care',
      'readTime': '7 min read',
      'difficulty': 'Beginner',
      'content': '''
Essential baby care skills every dad should master.

**Diaper Changing:**
1. Gather supplies before starting
2. Clean thoroughly from front to back
3. Apply barrier cream if needed
4. Secure diaper snugly but not tight
5. Wash hands thoroughly after

**Feeding Tips:**
• Support baby's head and neck
• Watch for hunger cues
• Burp frequently during feeding
• Keep feeding times calm and quiet
• Track feeding times and amounts

**Bathing Basics:**
• Use lukewarm water (98-100°F)
• Support baby's head and shoulders
• Start with face, work down
• Keep sessions short (5-10 minutes)
• Have towel ready immediately

**Safety First:**
• Never leave baby unattended
• Support head and neck always
• Keep one hand on baby during changes
• Baby-proof your home gradually
• Learn infant CPR

**Bonding Activities:**
• Skin-to-skin contact
• Reading aloud
• Singing or talking
• Gentle massage
• Eye contact during care
      ''',
      'icon': Icons.baby_changing_station,
      'color': Colors.orange,
      'completed': false,
    },
  ];

  final List<Map<String, dynamic>> _videos = [
    {
      'id': '1',
      'title': 'Swaddling Techniques for Better Sleep',
      'category': 'Sleep Routines',
      'duration': '3:45',
      'thumbnail': 'https://via.placeholder.com/300x200?text=Swaddling+Video',
      'url': 'https://www.youtube.com/watch?v=example1',
      'description': 'Learn proper swaddling techniques to help your baby sleep better and feel secure.',
      'views': 1250,
      'rating': 4.8,
    },
    {
      'id': '2',
      'title': 'Baby Massage for Relaxation',
      'category': 'Calming Techniques',
      'duration': '5:20',
      'thumbnail': 'https://via.placeholder.com/300x200?text=Baby+Massage',
      'url': 'https://www.youtube.com/watch?v=example2',
      'description': 'Gentle massage techniques to calm your baby and promote bonding.',
      'views': 890,
      'rating': 4.9,
    },
    {
      'id': '3',
      'title': 'Postpartum Support for Partners',
      'category': 'Supporting Mom',
      'duration': '8:15',
      'thumbnail': 'https://via.placeholder.com/300x200?text=Partner+Support',
      'url': 'https://www.youtube.com/watch?v=example3',
      'description': 'How to support your partner through the postpartum period.',
      'views': 2100,
      'rating': 4.7,
    },
    {
      'id': '4',
      'title': 'Diaper Changing Like a Pro',
      'category': 'Baby Care',
      'duration': '4:30',
      'thumbnail': 'https://via.placeholder.com/300x200?text=Diaper+Changing',
      'url': 'https://www.youtube.com/watch?v=example4',
      'description': 'Master the art of quick and efficient diaper changes.',
      'views': 1680,
      'rating': 4.6,
    },
  ];

  final List<Map<String, dynamic>> _challenges = [
    {
      'id': '1',
      'title': 'Sleep Routine Expert',
      'category': 'Sleep Routines',
      'difficulty': 'Beginner',
      'questions': 5,
      'timeLimit': 300, // 5 minutes
      'description': 'Test your knowledge about baby sleep patterns and routines.',
      'icon': Icons.bedtime,
      'color': Colors.indigo,
      'completed': false,
      'score': 0,
      'questionsData': [
        {
          'question': 'How many hours do newborns typically sleep per day?',
          'options': ['8-10 hours', '12-14 hours', '14-17 hours', '18-20 hours'],
          'correct': 2,
          'explanation': 'Newborns sleep 14-17 hours per day, but in short bursts of 2-4 hours.',
        },
        {
          'question': 'What is the typical sleep cycle length for babies?',
          'options': ['30-40 minutes', '50-60 minutes', '90 minutes', '2 hours'],
          'correct': 1,
          'explanation': 'Baby sleep cycles are 50-60 minutes, shorter than adult cycles of 90 minutes.',
        },
        {
          'question': 'When do baby sleep patterns typically mature?',
          'options': ['1-2 months', '3-4 months', '6-8 months', '12 months'],
          'correct': 1,
          'explanation': 'Sleep patterns usually mature around 3-4 months when babies can sleep for longer stretches.',
        },
        {
          'question': 'Which is NOT recommended for better baby sleep?',
          'options': ['Dark room', 'White noise', 'Bright lights', 'Cool temperature'],
          'correct': 2,
          'explanation': 'Bright lights can interfere with sleep. Keep the room dark to promote better sleep.',
        },
        {
          'question': 'What should you do if baby shows sleep cues?',
          'options': ['Play more', 'Start bedtime routine', 'Feed immediately', 'Change diaper'],
          'correct': 1,
          'explanation': 'Sleep cues like yawning and rubbing eyes mean it\'s time to start the bedtime routine.',
        },
      ],
    },
    {
      'id': '2',
      'title': 'Calming Techniques Master',
      'category': 'Calming Techniques',
      'difficulty': 'Intermediate',
      'questions': 6,
      'timeLimit': 360,
      'description': 'Master the art of soothing a crying baby with proven techniques.',
      'icon': Icons.child_care,
      'color': Colors.teal,
      'completed': false,
      'score': 0,
      'questionsData': [
        {
          'question': 'What does the "S" in the 5 S\'s method stand for? (First S)',
          'options': ['Sleep', 'Swaddle', 'Soothe', 'Silence'],
          'correct': 1,
          'explanation': 'The first S is Swaddle - wrapping baby snugly in a blanket for security.',
        },
        {
          'question': 'Which position is safe for calming but NOT for sleeping?',
          'options': ['Back', 'Side', 'Stomach', 'Both side and stomach'],
          'correct': 3,
          'explanation': 'Side and stomach positions can calm babies but are unsafe for sleep. Always place babies on their back to sleep.',
        },
        {
          'question': 'How long should you try calming techniques before taking a break?',
          'options': ['5 minutes', '15 minutes', '30 minutes', '1 hour'],
          'correct': 1,
          'explanation': 'If techniques aren\'t working after 15 minutes, it\'s okay to take a break and try again.',
        },
        {
          'question': 'What is considered excessive crying that may indicate colic?',
          'options': ['1 hour daily', '2 hours daily', '3+ hours daily for 3+ days', '30 minutes daily'],
          'correct': 2,
          'explanation': 'Crying more than 3 hours daily for 3 or more days may indicate colic and should be discussed with a pediatrician.',
        },
        {
          'question': 'Which is the most effective first step when baby cries?',
          'options': ['Check basic needs', 'Start swaddling', 'Play music', 'Go outside'],
          'correct': 0,
          'explanation': 'Always check basic needs first: hunger, diaper, temperature, and comfort.',
        },
        {
          'question': 'What type of movement is most calming for babies?',
          'options': ['Fast bouncing', 'Gentle rhythmic swaying', 'Spinning', 'Jumping'],
          'correct': 1,
          'explanation': 'Gentle, rhythmic movements mimic the motion babies felt in the womb and are most calming.',
        },
      ],
    },
    {
      'id': '3',
      'title': 'Partner Support Champion',
      'category': 'Supporting Mom',
      'difficulty': 'Advanced',
      'questions': 7,
      'timeLimit': 420,
      'description': 'Learn how to be the best support system for your partner during this journey.',
      'icon': Icons.favorite,
      'color': Colors.pink,
      'completed': false,
      'score': 0,
      'questionsData': [
        {
          'question': 'What is the most important emotional support you can provide?',
          'options': ['Giving advice', 'Listening without judgment', 'Solving problems', 'Comparing experiences'],
          'correct': 1,
          'explanation': 'Active listening without trying to fix everything is often the most valuable support.',
        },
        {
          'question': 'Which is a warning sign of postpartum depression?',
          'options': ['Occasional tiredness', 'Persistent sadness', 'Normal mood swings', 'Wanting help'],
          'correct': 1,
          'explanation': 'Persistent sadness, especially with loss of interest in activities, may indicate postpartum depression.',
        },
        {
          'question': 'How can you best support breastfeeding?',
          'options': ['Take over all feedings', 'Bring water and snacks', 'Set strict schedules', 'Limit feeding time'],
          'correct': 1,
          'explanation': 'Supporting breastfeeding means ensuring mom is comfortable, hydrated, and nourished.',
        },
        {
          'question': 'What should you do if your partner expresses feeling overwhelmed?',
          'options': ['Tell her it\'s normal', 'Take on more responsibilities', 'Suggest she rest more', 'All of the above'],
          'correct': 3,
          'explanation': 'Validate her feelings, take on more tasks, and encourage rest - all are important responses.',
        },
        {
          'question': 'When should you encourage professional help?',
          'options': ['Only in emergencies', 'At first sign of sadness', 'When symptoms persist or worsen', 'Never'],
          'correct': 2,
          'explanation': 'If symptoms of depression or anxiety persist or worsen, professional help should be sought.',
        },
        {
          'question': 'How can you help create a support network?',
          'options': ['Isolate from others', 'Connect with other parents', 'Avoid family help', 'Handle everything alone'],
          'correct': 1,
          'explanation': 'Connecting with other parents and accepting help from family creates a valuable support network.',
        },
        {
          'question': 'What\'s the best way to handle visitors?',
          'options': ['Let them come anytime', 'Ban all visitors', 'Coordinate and limit visits', 'Let partner handle all visits'],
          'correct': 2,
          'explanation': 'Coordinating visits and setting limits helps protect your partner\'s rest and recovery time.',
        },
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not open $url';
    }
  }

  void _markReadAsCompleted(String readId) {
    setState(() {
      final read = _quickReads.firstWhere((r) => r['id'] == readId);
      read['completed'] = true;
    });
    
    // In a real app, you would save this to Firebase
    _saveProgressToFirebase('read', readId, true);
  }

  void _startChallenge(Map<String, dynamic> challenge) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChallengeScreen(
          challenge: challenge,
          onComplete: (score) => _completeChallengeWithScore(challenge['id'], score),
        ),
      ),
    );
  }

  void _completeChallengeWithScore(String challengeId, int score) {
    setState(() {
      final challenge = _challenges.firstWhere((c) => c['id'] == challengeId);
      challenge['completed'] = true;
      challenge['score'] = score;
    });
    
    _saveProgressToFirebase('challenge', challengeId, true, score: score);
  }

  Future<void> _saveProgressToFirebase(String type, String itemId, bool completed, {int? score}) async {
    try {
      await _firestore.collection('dad_learning_progress').doc('${_auth.currentUser?.uid}_${type}_$itemId').set({
        'userId': _auth.currentUser?.uid,
        'type': type,
        'itemId': itemId,
        'completed': completed,
        'score': score,
        'completedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving progress: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dad Learning Hub'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.article), text: 'Quick Reads'),
            Tab(icon: Icon(Icons.play_circle), text: 'Videos'),
            Tab(icon: Icon(Icons.quiz), text: 'Challenges'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildQuickReadsTab(),
          _buildVideosTab(),
          _buildChallengesTab(),
        ],
      ),
    );
  }

  Widget _buildQuickReadsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _quickReads.length,
      itemBuilder: (context, index) {
        final read = _quickReads[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            onTap: () => _openReadingScreen(read),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (read['color'] as MaterialColor)[50]!,
                    (read['color'] as MaterialColor)[100]!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: read['color'],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          read['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              read['title'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              read['category'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (read['completed'])
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: read['color'],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          read['readTime'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          read['difficulty'],
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideosTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _videos.length,
      itemBuilder: (context, index) {
        final video = _videos[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            onTap: () => _openLink(video['url']),
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_fill,
                          size: 60,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              video['duration'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video['title'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        video['description'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              video['category'],
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Icon(Icons.visibility, size: 16, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                '${video['views']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(Icons.star, size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                '${video['rating']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChallengesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _challenges.length,
      itemBuilder: (context, index) {
        final challenge = _challenges[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            onTap: () => _startChallenge(challenge),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (challenge['color'] as MaterialColor)[50]!,
                    (challenge['color'] as MaterialColor)[100]!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: challenge['color'],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          challenge['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              challenge['title'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              challenge['category'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (challenge['completed'])
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${challenge['score']}/${challenge['questions']}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    challenge['description'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInfoChip(
                        '${challenge['questions']} Questions',
                        Icons.quiz,
                        challenge['color'],
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        '${challenge['timeLimit'] ~/ 60} min',
                        Icons.timer,
                        Colors.grey.shade600,
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        challenge['difficulty'],
                        Icons.trending_up,
                        _getDifficultyColor(challenge['difficulty']),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _openReadingScreen(Map<String, dynamic> read) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadingScreen(
          read: read,
          onComplete: () => _markReadAsCompleted(read['id']),
        ),
      ),
    );
  }
}

class ReadingScreen extends StatelessWidget {
  final Map<String, dynamic> read;
  final VoidCallback onComplete;

  const ReadingScreen({
    super.key,
    required this.read,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(read['title']),
        backgroundColor: read['color'],
        foregroundColor: Colors.white,
        actions: [
          if (!read['completed'])
            TextButton(
              onPressed: () {
                onComplete();
                Navigator.pop(context);
              },
              child: const Text(
                'Mark Complete',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: read['color'],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    read['category'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  read['readTime'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  read['difficulty'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              read['content'],
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 32),
            if (!read['completed'])
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    onComplete();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: read['color'],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Mark as Complete',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChallengeScreen extends StatefulWidget {
  final Map<String, dynamic> challenge;
  final Function(int) onComplete;

  const ChallengeScreen({
    super.key,
    required this.challenge,
    required this.onComplete,
  });

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  int currentQuestion = 0;
  int score = 0;
  int? selectedAnswer;
  bool showExplanation = false;
  late int timeLeft;
  late List<Map<String, dynamic>> questions;

  @override
  void initState() {
    super.initState();
    questions = List<Map<String, dynamic>>.from(widget.challenge['questionsData']);
    timeLeft = widget.challenge['timeLimit'];
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && timeLeft > 0) {
        setState(() {
          timeLeft--;
        });
        _startTimer();
      } else if (timeLeft == 0) {
        _finishChallenge();
      }
    });
  }

  void _selectAnswer(int index) {
    if (selectedAnswer == null) {
      setState(() {
        selectedAnswer = index;
        showExplanation = true;
        if (index == questions[currentQuestion]['correct']) {
          score++;
        }
      });
    }
  }

  void _nextQuestion() {
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
        showExplanation = false;
      });
    } else {
      _finishChallenge();
    }
  }

  void _finishChallenge() {
    widget.onComplete(score);
    Navigator.pop(context);
    
    // Show results dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Challenge Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              score >= questions.length * 0.7 ? Icons.celebration : Icons.thumb_up,
              size: 60,
              color: score >= questions.length * 0.7 ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              'Your Score: $score/${questions.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              score >= questions.length * 0.7 
                  ? 'Excellent work! You\'re a parenting pro!'
                  : 'Good effort! Keep learning and try again.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.challenge['title']),
        backgroundColor: widget.challenge['color'],
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${timeLeft ~/ 60}:${(timeLeft % 60).toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: (currentQuestion + 1) / questions.length,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(widget.challenge['color']),
            ),
            const SizedBox(height: 20),
            Text(
              'Question ${currentQuestion + 1} of ${questions.length}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              question['question'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: question['options'].length,
                itemBuilder: (context, index) {
                  final isSelected = selectedAnswer == index;
                  final isCorrect = index == question['correct'];
                  final showResult = showExplanation;
                  
                  Color? backgroundColor;
                  Color? borderColor;
                  
                  if (showResult) {
                    if (isCorrect) {
                      backgroundColor = Colors.green.shade100;
                      borderColor = Colors.green;
                    } else if (isSelected && !isCorrect) {
                      backgroundColor = Colors.red.shade100;
                      borderColor = Colors.red;
                    }
                  } else if (isSelected) {
                    backgroundColor = (widget.challenge['color'] as MaterialColor)[100];
                    borderColor = widget.challenge['color'];
                  }
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _selectAnswer(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: backgroundColor ?? Colors.grey.shade50,
                          border: Border.all(
                            color: borderColor ?? Colors.grey.shade300,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: borderColor ?? Colors.grey.shade400,
                              ),
                              child: Center(
                                child: Text(
                                  String.fromCharCode(65 + index), // A, B, C, D
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                question['options'][index],
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            if (showResult && isCorrect)
                              const Icon(Icons.check_circle, color: Colors.green),
                            if (showResult && isSelected && !isCorrect)
                              const Icon(Icons.cancel, color: Colors.red),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (showExplanation) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.blue.shade600),
                        const SizedBox(width: 8),
                        Text(
                          'Explanation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question['explanation'],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.challenge['color'],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    currentQuestion < questions.length - 1 ? 'Next Question' : 'Finish Challenge',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}