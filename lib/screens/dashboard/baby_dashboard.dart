import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/family_service.dart';

// Updated imports with your filenames
import 'shared/baby_support.dart'; // For Instant Baby Reactions & Solutions
import 'shared/diaper_changing.dart';
import 'shared/growth_tracking.dart';
import 'shared/medical_records.dart';
import 'shared/reminders.dart';
import 'shared/shared_notes.dart';
import 'shared/todo.dart';
import 'shared/vaccinaton_shedule.dart';
import 'shared/feeding_logs.dart';
import 'shared/sleep_tracker.dart';
import 'shared/milestones.dart';
import 'shared/photoandgallery.dart';
import 'shared/bathing_guide.dart';
import 'shared/baby_guide.dart';
import 'shared/shopping.dart';
import 'shared/baby_names.dart';
import 'shared/baby_month_data.dart';
import '../../widgets/emergency_fab.dart';

class BabyDashboard extends StatefulWidget {
  const BabyDashboard({super.key, required this.babyId});

  final String babyId; // This is now the familyCode

  @override
  State<BabyDashboard> createState() => _BabyDashboardState();
}

class _BabyDashboardState extends State<BabyDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int selectedMonth = 1; // Baby month (1 to 12)
  Map<String, dynamic>? babyData;

  @override
  void initState() {
    super.initState();
    _loadBabyData();
  }

  Future<void> _loadBabyData() async {
    print('BabyDashboard: Loading baby data for familyCode: ${widget.babyId}');
    try {
      final familyData = await FamilyService.getFamilyData(widget.babyId);
      print('BabyDashboard: Family data received: $familyData');

      if (familyData != null) {
        setState(() {
          babyData = familyData;
          // Derive selected month from baby's DOB (clamped 1..12)
          final ts = familyData['babyDob'] as Timestamp?;
          if (ts != null) {
            final birthDate = ts.toDate();
            final now = DateTime.now();
            final days = now.difference(birthDate).inDays;
            int months = (days / 30.44).floor();
            if (months < 1) months = 1;
            if (months > 12) months = 12;
            selectedMonth = months;
          } else {
            selectedMonth = 1;
          }
        });
        print('BabyDashboard: Baby data loaded successfully');
      } else {
        print('BabyDashboard: No family data found for code: ${widget.babyId}');
        // If no family data found, set empty data to prevent infinite loading
        setState(() {
          babyData = {
            'babyName': 'Baby',
            'babyDob': Timestamp.fromDate(
              DateTime.now().subtract(const Duration(days: 30)),
            ),
            'babyGender': 'Unknown',
          };
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Family data not found. Please check your family code.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading baby data: $e');
      // Set fallback data on error to prevent infinite loading
      setState(() {
        babyData = {
          'babyName': 'Baby',
          'babyDob': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(days: 30)),
          ),
          'babyGender': 'Unknown',
        };
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading baby data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildFeatureIcon({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: (iconColor ?? Colors.pinkAccent).withOpacity(0.2),
        highlightColor: (iconColor ?? Colors.pinkAccent).withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: iconColor ?? Colors.pinkAccent),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBabyInfoCard() {
    if (babyData == null) return const SizedBox.shrink();

    final babyName = babyData!['babyName'] ?? 'Baby';
    final babyDob = babyData!['babyDob'] as Timestamp?;
    final babyGender = babyData!['babyGender'] ?? 'Unknown';

    // Calculate age
    String ageText = 'Unknown age';
    if (babyDob != null) {
      final birthDate = babyDob.toDate();
      final now = DateTime.now();
      final difference = now.difference(birthDate);
      final days = difference.inDays;
      final months = (days / 30.44).floor(); // Average days per month
      final years = (days / 365.25).floor(); // Average days per year

      if (years > 0) {
        ageText = '$years year${years > 1 ? 's' : ''} old';
      } else if (months > 0) {
        ageText = '$months month${months > 1 ? 's' : ''} old';
      } else {
        ageText = '$days day${days > 1 ? 's' : ''} old';
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade300, Colors.pink.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white.withOpacity(0.3),
            child: Icon(
              babyGender.toLowerCase() == 'male'
                  ? Icons.boy
                  : babyGender.toLowerCase() == 'female'
                  ? Icons.girl
                  : Icons.baby_changing_station,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  babyName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ageText,
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gender: $babyGender',
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
                if (babyDob != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Born: ${DateFormat('MMM dd, yyyy').format(babyDob.toDate())}',
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthNavigator() {
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: selectedMonth > 1
              ? () => setState(
                  () => selectedMonth = (selectedMonth - 1).clamp(1, 12),
                )
              : null,
          icon: const Icon(Icons.chevron_left, size: 28),
          color: Colors.pinkAccent,
        ),
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.pinkAccent),
              ),
              child: Text(
                'Month $selectedMonth',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.pinkAccent,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: selectedMonth < 12
              ? () => setState(
                  () => selectedMonth = (selectedMonth + 1).clamp(1, 12),
                )
              : null,
          icon: const Icon(Icons.chevron_right, size: 28),
          color: Colors.pinkAccent,
        ),
      ],
    );
  }

  Widget _buildMonthSummaryCard() {
    final data = BabyMonthData.get(selectedMonth);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info, color: Colors.pinkAccent),
                const SizedBox(width: 8),
                Text(
                  'What to expect in month ${data.month}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(data.summary),
            const SizedBox(height: 12),
            _summaryRow(Icons.local_dining, 'Feeding', data.feeding),
            _summaryRow(Icons.bedtime, 'Sleep', data.sleep),
            _summaryRow(Icons.show_chart, 'Growth', data.growth),
            const SizedBox(height: 8),
            const Text(
              'Common Milestones:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: data.milestones
                  .map(
                    (m) => Chip(
                      label: Text(m),
                      backgroundColor: Colors.pink.shade50,
                      side: const BorderSide(color: Colors.pinkAccent),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(IconData icon, String title, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.pinkAccent),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, height: 1.3),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (babyData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final parentName = _auth.currentUser?.displayName ?? 'Parent';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baby Dashboard'),
        backgroundColor: Colors.pinkAccent,
        elevation: 0,
      ),
      floatingActionButton: const EmergencyFAB(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Baby Info Card (always visible)
            _buildBabyInfoCard(),

            // Month Navigator + Summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMonthNavigator(),
            ),

            // Month summary content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _buildMonthSummaryCard(),
            ),

            // Features Grid
            Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  // Growth Tracking
                  _buildFeatureIcon(
                    title: 'Growth Tracking',
                    icon: Icons.show_chart,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Growth Tracking'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: GrowthTrackingWidget(
                            babyId: widget.babyId,
                            month: selectedMonth,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.green,
                  ),

                  // Feeding Logs
                  _buildFeatureIcon(
                    title: 'Feeding Logs',
                    icon: Icons.fastfood,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Feeding Logs'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: FeedingLogsWidget(
                            babyId: widget.babyId,
                            month: selectedMonth,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.orange,
                  ),

                  // Diaper Changes
                  _buildFeatureIcon(
                    title: 'Diaper Changes',
                    icon: Icons.baby_changing_station,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Diaper Changes'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: DiaperChanges(
                            babyId: widget.babyId,
                            parentName: parentName,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.brown,
                  ),

                  // Sleep Tracker
                  _buildFeatureIcon(
                    title: 'Sleep Tracker',
                    icon: Icons.hotel,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Sleep Tracker'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: SleepTracker(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.indigo,
                  ),

                  // Milestones
                  _buildFeatureIcon(
                    title: 'Milestones',
                    icon: Icons.flag,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Milestones'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: GrowthMilestonesWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.purple,
                  ),

                  // Shared Notes
                  _buildFeatureIcon(
                    title: 'Shared Notes',
                    icon: Icons.note,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Shared Notes'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: SharedNotesScreen(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.blue,
                  ),

                  // Vaccination Schedule
                  _buildFeatureIcon(
                    title: 'Vaccination',
                    icon: Icons.vaccines,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Vaccination Schedule'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: VaccinationScheduleWidget(
                            babyId: widget.babyId,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.red,
                  ),

                  // Medical Records
                  _buildFeatureIcon(
                    title: 'Medical Records',
                    icon: Icons.medical_services,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Medical Records'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: MedicalRecordsWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.teal,
                  ),

                  // Reminders
                  _buildFeatureIcon(
                    title: 'Reminders',
                    icon: Icons.alarm,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Reminders'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: RemindersWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.amber,
                  ),

                  // Photos & Gallery
                  _buildFeatureIcon(
                    title: 'Photos',
                    icon: Icons.photo_album,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Photos & Gallery'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: PhotoTimelineWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.pink,
                  ),

                  // Bathing Guide
                  _buildFeatureIcon(
                    title: 'Bathing Guide',
                    icon: Icons.bathtub,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Bathing Guide'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: BathingGuideWidget(
                            babyId: widget.babyId,
                            selectedMonth: selectedMonth,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.lightBlue,
                  ),

                  // Baby Guide
                  _buildFeatureIcon(
                    title: 'Baby Guide',
                    icon: Icons.child_care,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Baby Guide'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: BabyGuideWidget(
                            babyId: widget.babyId,
                            month: selectedMonth,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.deepOrange,
                  ),

                  // Instant Baby Reactions & Solutions
                  _buildFeatureIcon(
                    title: 'Baby Support',
                    icon: Icons.support_agent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Baby Support'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: InstantBabyReactionsWidget(
                            babyId: widget.babyId,
                          ),
                        ),
                      ),
                    ),
                    iconColor: Colors.cyan,
                  ),

                  // Shopping List
                  _buildFeatureIcon(
                    title: 'Shopping',
                    icon: Icons.shopping_cart,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Shopping List'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: SharedShoppingListWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.lime,
                  ),

                  // To-Do Checklist
                  _buildFeatureIcon(
                    title: 'To-Do List',
                    icon: Icons.check_box,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('To-Do Checklist'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: TodoChecklistWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.green.shade700,
                  ),

                  // Baby Names
                  _buildFeatureIcon(
                    title: 'Baby Names',
                    icon: Icons.abc,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Baby Names'),
                            backgroundColor: Colors.pinkAccent,
                          ),
                          body: BabyNamesWidget(babyId: widget.babyId),
                        ),
                      ),
                    ),
                    iconColor: Colors.purple.shade400,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),
    );
  }
}
