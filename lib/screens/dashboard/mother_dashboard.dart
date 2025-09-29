
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/family_service.dart';
import 'mother/weight_tracker.dart';
import 'mother/postpartum_care.dart';
import 'mother/exercises.dart';
import 'mother/medicine_tracker.dart';
import 'mother/mood_journal.dart';
import 'mother/diet_care.dart';
import 'mother/mental_wellness.dart';
import 'mother/appointment_reminders.dart';
import 'mother/monthly_health_tips.dart';
import '../profile/mother_profile_page.dart';
import 'baby_dashboard.dart';
import 'shared/notifications_page.dart';
import '../../widgets/emergency_fab.dart';

// Top-level _Feature class for dashboard features
class _Feature {
  final String title;
  final IconData icon;
  final Widget page;
  const _Feature(this.title, this.icon, this.page);
}

class MotherDashboard extends StatefulWidget {
  const MotherDashboard({super.key});

  @override
  State<MotherDashboard> createState() => _MotherDashboardState();
}

class _MotherDashboardState extends State<MotherDashboard> {
  String motherName = "Mom";
  int babyAgeInMonths = 0;
  String? familyCode;

  final List<String> babyTips = [
    "Month 1: Baby may start to recognize your voice.",
    "Month 2: Baby smiles! Time for tummy time.",
    "Month 3: Neck strength improves.",
    "Month 4: Baby can lift head steadily.",
    "Month 5: Reaches and grabs toys.",
    "Month 6: Starts rolling over.",
    "Month 7: Sits without support.",
    "Month 8: Begins crawling.",
    "Month 9: Stands with help.",
    "Month 10: Waves, claps hands.",
    "Month 11: Starts cruising on furniture.",
    "Month 12: May try first steps!",
  ];

  final List<String> momTips = [
    "Rest, hydrate, and accept help.",
    "Focus on light pelvic floor exercises.",
    "Talk to someone about emotions.",
    "Make time for skin-to-skin contact.",
    "Start gentle walks and stretching.",
    "Balance sleep and nutrition.",
    "Plan small self-care routines.",
    "Eat high-protein foods for energy.",
    "Stay connected with friends/family.",
    "Start low-impact yoga or meditation.",
    "Celebrate your journey and progress.",
    "Get regular checkups and treat yourself kindly.",
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    print('MotherDashboard: Fetching user data for user: ${user?.uid}');
    if (user != null) {
      try {
        // Get user data
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          familyCode = userData['familyCode'];
          print('MotherDashboard: User data loaded, familyCode: $familyCode');

          // Get family data for baby information
          final familyData = await FamilyService.getCurrentUserFamily();
          print('MotherDashboard: Family data: $familyData');

          setState(() {
            motherName = userData['motherName'] ?? userData['name'] ?? "Mom";

            if (familyData != null && familyData['babyDob'] != null) {
              Timestamp dobTimestamp = familyData['babyDob'];
              DateTime babyDob = dobTimestamp.toDate();
              babyAgeInMonths = DateTime.now().difference(babyDob).inDays ~/ 30;
              if (babyAgeInMonths < 0) babyAgeInMonths = 0;
              if (babyAgeInMonths > 11) babyAgeInMonths = 11;
            }
          });
        }
      } catch (e) {
        print('Error fetching user data: $e');
        // Fallback to basic user data if family service fails
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            motherName = data['motherName'] ?? data['name'] ?? "Mom";
            familyCode = data['familyCode'];
          });
          print(
            'MotherDashboard: Fallback data loaded, familyCode: $familyCode',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = babyAgeInMonths + 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mother Dashboard'),
        backgroundColor: Colors.pink.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MotherProfilePage(isEditing: true),
                ),
              );
            },
            tooltip: 'Profile',
          ),
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsPage(),
                ),
              );
            },
            tooltip: 'Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeaderCard(context, currentMonth),
          const SizedBox(height: 12),

          // Tips section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildTipCard(
                  context,
                  icon: Icons.child_care,
                  title: 'Baby Tip',
                  text: babyTips[babyAgeInMonths],
                  color: Colors.purple,
                ),
                const SizedBox(height: 8),
                _buildTipCard(
                  context,
                  icon: Icons.favorite,
                  title: 'Mom Self-care Tip',
                  text: momTips[babyAgeInMonths],
                  color: Colors.pink,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Baby Dashboard button
          if (familyCode != null && familyCode!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BabyDashboard(babyId: familyCode!),
                    ),
                  );
                },
                icon: const Icon(Icons.baby_changing_station, color: Colors.white),
                label: const Text('Go to Baby Dashboard',
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Features Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: features.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                final feature = features[index];
                final colors = _getFeatureColors(index);

                return Hero(
                  tag: 'mom_feature_${feature.title}',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => feature.page),
                      ),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: colors[1].withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  feature.icon,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                feature.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  height: 1.2,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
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
      floatingActionButton: const EmergencyFAB(),
    );
  }

  // Header card with gradient
  Widget _buildHeaderCard(BuildContext context, int currentMonth) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade400, Colors.pink.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, $motherName!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your baby is $currentMonth month${currentMonth > 1 ? 's' : ''} old',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      DateTime.now().toLocal().toString().split(' ').first,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable tip card with soft background
  Widget _buildTipCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String text,
    required MaterialColor color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(text,
                    style: TextStyle(
                      color: Colors.grey[800],
                    )),
              ],
            ),
          )
        ],
      ),
    );
  }

  // Features for mother dashboard
  List<_Feature> get features => [
        _Feature('Weight Tracker', Icons.monitor_weight, WeightTrackerPage()),
        _Feature('Postpartum Care', Icons.favorite, PostpartumCarePage()),
        _Feature('Exercises', Icons.fitness_center, ExercisesForMomPage()),
        _Feature('Medicine', Icons.medication, MedicineTrackerPage()),
        _Feature('Mood Journal', Icons.emoji_emotions, MoodJournalPage()),
        _Feature('Diet Care', Icons.restaurant_menu, DietCarePage()),
        _Feature('Mental Wellness', Icons.psychology, MentalWellnessPage()),
        _Feature('Appointments', Icons.calendar_today, AppointmentReminderPage()),
        _Feature('Health Tips', Icons.health_and_safety, MonthlyHealthTipsPage()),
      ];

  // Color sets for grid items
  List<Color> _getFeatureColors(int index) {
    final colorSets = [
      [Colors.pink.shade400, Colors.pink.shade600],
      [Colors.purple.shade400, Colors.purple.shade600],
      [Colors.deepPurple.shade400, Colors.deepPurple.shade600],
      [Colors.teal.shade400, Colors.teal.shade600],
      [Colors.orange.shade400, Colors.orange.shade600],
      [Colors.red.shade400, Colors.red.shade600],
      [Colors.indigo.shade400, Colors.indigo.shade600],
      [Colors.green.shade400, Colors.green.shade600],
      [Colors.amber.shade400, Colors.amber.shade600],
    ];
    return colorSets[index % colorSets.length];
  }


}
