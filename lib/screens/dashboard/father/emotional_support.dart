import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/family_service.dart';

class EmotionalSupportPage extends StatefulWidget {
  const EmotionalSupportPage({super.key});

  @override
  State<EmotionalSupportPage> createState() => _EmotionalSupportPageState();
}

class _EmotionalSupportPageState extends State<EmotionalSupportPage> with TickerProviderStateMixin {


  Widget _buildMiniSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...items
            .take(3)
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: Text(item, style: const TextStyle(fontSize: 14)),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
        if (items.length > 3)
          Text(
            '... and {items.length - 3} more',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
  final List<Map<String, String>> postpartumArticles = [
    {
      'title': 'Understanding Postpartum Depression',
      'url': 'https://www.mayoclinic.org/diseases-conditions/postpartum-depression/symptoms-causes/syc-20376617',
    },
    {
      'title': 'How Partners Can Support Postpartum Recovery',
      'url': 'https://www.parents.com/parenting/moms/healthy-mom/ways-dads-can-help-after-baby/',
    },
    {
      'title': 'Postpartum Care: What Partners Should Know',
      'url': 'https://www.acog.org/womens-health/faqs/postpartum-care',
    },
  ];

  final List<Map<String, String>> supportVideos = [
    {
      'title': 'How to Support Your Partner After Childbirth',
      'url': 'https://www.youtube.com/watch?v=QwqgkU5pY7A',
    },
    {
      'title': 'Postpartum Partner Support Tips',
      'url': 'https://www.youtube.com/watch?v=2QKQJQFQK2g',
    },
    {
      'title': 'Understanding Postpartum Emotions',
      'url': 'https://www.youtube.com/watch?v=6Q1vQbQbKjA',
    },
  ];
  late TabController _tabController;
  Map<String, dynamic>? familyData;
  int babyAgeInMonths = 0;
  String partnerName = "Your Partner";
  bool isLoading = true;

  final Map<int, Map<String, dynamic>> stageSupport = {
    0: {
      'title': 'Newborn Stage (0-1 months)',
      'partnerNeeds': [
        'Physical recovery from childbirth',
        'Establishing breastfeeding',
        'Sleep deprivation',
        'Hormonal changes',
        'Emotional adjustment',
      ],
      'howToHelp': [
        'Take over night diaper changes',
        'Bring her water and snacks while breastfeeding',
        'Handle household chores',
        'Give her time to rest and shower',
        'Listen without trying to fix everything',
        'Reassure her that she\'s doing great',
      ],
      'quickActions': [
        'Prepare a healthy meal',
        'Run a warm bath',
        'Take baby for a walk so she can nap',
        'Do the laundry',
        'Order groceries online',
      ],
    },
    1: {
      'title': 'Early Infancy (1-3 months)',
      'partnerNeeds': [
        'Continued physical recovery',
        'Building confidence as a mother',
        'Managing baby\'s sleep patterns',
        'Dealing with baby blues or postpartum depression',
        'Social isolation',
      ],
      'howToHelp': [
        'Encourage her parenting decisions',
        'Plan short outings together',
        'Take turns with night feedings',
        'Compliment her mothering skills',
        'Arrange visits with friends/family',
        'Watch for signs of postpartum depression',
      ],
      'quickActions': [
        'Schedule a date night at home',
        'Invite her friends over',
        'Take cute photos of her with baby',
        'Give her a massage',
        'Plan a picnic in the park',
      ],
    },
    2: {
      'title': 'Growing Confidence (3-6 months)',
      'partnerNeeds': [
        'Returning to pre-pregnancy activities',
        'Balancing personal identity with motherhood',
        'Managing work-life balance if returning to work',
        'Physical fitness and body image concerns',
        'Maintaining relationship intimacy',
      ],
      'howToHelp': [
        'Support her career decisions',
        'Encourage her hobbies and interests',
        'Plan regular date nights',
        'Compliment her appearance',
        'Share parenting responsibilities equally',
        'Be patient with intimacy',
      ],
      'quickActions': [
        'Book a spa day',
        'Plan a weekend getaway',
        'Buy her favorite flowers',
        'Surprise her with a new outfit',
        'Arrange childcare for a few hours',
      ],
    },
    3: {
      'title': 'Established Routine (6-12 months)',
      'partnerNeeds': [
        'Managing an active baby',
        'Sleep training challenges',
        'Introducing solid foods',
        'Maintaining social connections',
        'Planning for the future',
      ],
      'howToHelp': [
        'Share meal preparation duties',
        'Take turns with sleep training',
        'Plan family activities',
        'Support her social needs',
        'Discuss future family plans together',
        'Celebrate parenting milestones',
      ],
      'quickActions': [
        'Plan a family photoshoot',
        'Organize a playdate',
        'Cook her favorite dinner',
        'Plan a family vacation',
        'Write her a love letter',
      ],
    },
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadFamilyData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFamilyData() async {
    try {
      final family = await FamilyService.getCurrentUserFamily();
      if (family != null) {
        setState(() {
          familyData = family;
          if (family['babyDob'] != null) {
            Timestamp dobTimestamp = family['babyDob'];
            DateTime babyDob = dobTimestamp.toDate();
            babyAgeInMonths = DateTime.now().difference(babyDob).inDays ~/ 30;
            if (babyAgeInMonths < 0) babyAgeInMonths = 0;
          }

          // Get partner name from family members
          final members = family['members'] as Map<String, dynamic>? ?? {};
          for (var member in members.values) {
            if (member['role'] == 'mother') {
              partnerName = member['name'] ?? 'Your Partner';
              break;
            }
          }
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading family data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  int get currentStage {
    if (babyAgeInMonths <= 1) return 0;
    if (babyAgeInMonths <= 3) return 1;
    if (babyAgeInMonths <= 6) return 2;
    return 3;
  }

  Future<void> _openLink(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not open $url';
    }
  }

  Future<void> _logSupportAction(String action) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('support_actions').add({
        'userId': user.uid,
        'action': action,
        'timestamp': FieldValue.serverTimestamp(),
        'babyAge': babyAgeInMonths,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Great! "$action" logged as completed'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emotional Support'),
        backgroundColor: Colors.purple.shade600,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Current Stage'),
            Tab(text: 'Quick Help'),
            Tab(text: 'All Stages'),
            Tab(text: 'Resources'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCurrentStageTab(),
          _buildQuickHelpTab(),
          _buildAllStagesTab(),
          _buildResourcesTab(),
        ],
      ),
    );
  }

  Widget _buildResourcesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Postpartum Care Articles',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...postpartumArticles.map((article) => ListTile(
                leading: const Icon(Icons.article, color: Colors.deepPurple),
                title: Text(article['title']!),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openLink(article['url']!),
              )),
          const SizedBox(height: 24),
          Text(
            'Videos: How to Support Your Partner',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...supportVideos.map((video) => ListTile(
                leading: const Icon(Icons.play_circle_fill, color: Colors.redAccent),
                title: Text(video['title']!),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openLink(video['url']!),
              )),
        ],
      ),
    );
  }

  Widget _buildCurrentStageTab() {
    final stage = stageSupport[currentStage]!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.purple.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage['title'],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Baby is ${babyAgeInMonths + 1} month${babyAgeInMonths + 1 > 1 ? 's' : ''} old',
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildSectionCard(
            'What $partnerName Needs Right Now',
            stage['partnerNeeds'],
            Icons.favorite,
            Colors.pink,
          ),

          const SizedBox(height: 16),

          _buildSectionCard(
            'How You Can Help',
            stage['howToHelp'],
            Icons.support_agent,
            Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickHelpTab() {
    final stage = stageSupport[currentStage]!;
    final quickActions = stage['quickActions'] as List<String>;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions for $partnerName',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap any action when you complete it!',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: quickActions.length,
              itemBuilder: (context, index) {
                final action = quickActions[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _logSupportAction(action),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.green.shade300,
                              Colors.green.shade400,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.touch_app,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                action,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllStagesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stageSupport.length,
      itemBuilder: (context, index) {
        final stage = stageSupport[index]!;
        final isCurrentStage = index == currentStage;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Card(
            elevation: isCurrentStage ? 8 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: isCurrentStage
                  ? BorderSide(color: Colors.purple.shade400, width: 2)
                  : BorderSide.none,
            ),
            child: ExpansionTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCurrentStage
                      ? Colors.purple.shade400
                      : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: isCurrentStage ? Colors.white : Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                stage['title'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isCurrentStage ? Colors.purple.shade700 : null,
                ),
              ),
              subtitle: isCurrentStage
                  ? const Text(
                      'Current Stage',
                      style: TextStyle(color: Colors.purple),
                    )
                  : null,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMiniSection('Partner Needs', stage['partnerNeeds']),
                      const SizedBox(height: 12),
                      _buildMiniSection('How to Help', stage['howToHelp']),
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


  Widget _buildSectionCard(
    String title,
    List<String> items,
    IconData icon,
    MaterialColor color,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.shade100, color.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color.shade600, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color.shade600,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }

}
