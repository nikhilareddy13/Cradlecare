// mental_wellness_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class MentalWellnessPage extends StatefulWidget {
  const MentalWellnessPage({super.key});

  @override
  State<MentalWellnessPage> createState() => _MentalWellnessPageState();
}

class _MentalWellnessPageState extends State<MentalWellnessPage> {
  final _moodEmojis = ["😢", "😐", "😊", "😄", "🤩"];
  final _moodLabels = ["Sad", "Okay", "Good", "Happy", "Great"];
  int? _selectedMood;
  final _noteController = TextEditingController();
  final _gratitudeController = TextEditingController();
  bool _loading = false;
  User? user;
  List<Map<String, dynamic>> moodHistory = [];
  List<String> gratitudeNotes = [];
  String dailyAffirmation = "You are doing an amazing job! 💪";
  int _breathingStep = 0;
  Timer? _breathingTimer;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _fetchMoodHistory();
  }

  Future<void> _fetchMoodHistory() async {
    if (user == null) return;
    setState(() => _loading = true);
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('mood_logs')
        .orderBy('date', descending: true)
        .limit(7)
        .get();

    setState(() {
      moodHistory = snapshot.docs
          .map((e) => {
                'date': (e['date'] as Timestamp).toDate(),
                'mood': e['mood'],
                'note': e['note'],
              })
          .toList();
      _loading = false;
    });
  }

  Future<void> _submitMood() async {
    if (_selectedMood == null) return;
    final now = DateTime.now();
    final docId = DateFormat('yyyy-MM-dd').format(now);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('mood_logs')
        .doc(docId)
        .set({
      'date': Timestamp.fromDate(now),
      'mood': _selectedMood,
      'note': _noteController.text.trim(),
    });
    setState(() {
      _selectedMood = null;
      _noteController.clear();
    });
    _fetchMoodHistory();
  }

  void _startBreathingAnimation() {
    _breathingStep = 0;
    _breathingTimer?.cancel();
    _breathingTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      setState(() {
        _breathingStep = (_breathingStep + 1) % 3;
      });
    });
  }

  Widget _buildMoodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_moodEmojis.length, (index) {
        final selected = _selectedMood == index;
        return GestureDetector(
          onTap: () => setState(() => _selectedMood = index),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected ? Colors.pink.shade100 : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _moodEmojis[index],
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              Text(
                _moodLabels[index],
                style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.pink : Colors.grey.shade600),
              )
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMoodChart() {
    if (moodHistory.isEmpty) {
      return const Text("No mood data yet");
    }

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= moodHistory.length) return const SizedBox();
                  final date = moodHistory[index]['date'] as DateTime;
                  return Text(DateFormat('E').format(date), style: const TextStyle(fontSize: 10));
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) => Text(_moodLabels[value.toInt()]),
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                moodHistory.length,
                (i) => FlSpot(i.toDouble(), (moodHistory[i]['mood'] as int).toDouble()),
              ),
              isCurved: true,
              barWidth: 3,
              color: Colors.pink,
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathingWidget() {
    final texts = ["Inhale", "Hold", "Exhale"];
    final sizes = [150.0, 180.0, 130.0];
    return Column(
      children: [
        Text("Breathe with me", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(seconds: 3),
          height: sizes[_breathingStep],
          width: sizes[_breathingStep],
          decoration: BoxDecoration(
            color: Colors.pinkAccent.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(texts[_breathingStep], style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _startBreathingAnimation,
          child: const Text("Start Breathing"),
        )
      ],
    );
  }

  Widget _buildGratitudeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Gratitude Journal", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _gratitudeController,
          decoration: const InputDecoration(
            hintText: "I’m grateful for...",
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: (val) {
            setState(() => gratitudeNotes.add(val));
            _gratitudeController.clear();
          },
        ),
        const SizedBox(height: 10),
        ...gratitudeNotes.map((e) => ListTile(title: Text("• $e")))
      ],
    );
  }

  Widget _buildEmergencyHelp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Need Support?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text("You can talk to someone right now. Don’t hesitate.", style: TextStyle(fontSize: 14)),
        TextButton.icon(
          icon: const Icon(Icons.phone, color: Colors.red),
          label: const Text("Call Support Line: 1800-123-456"),
          onPressed: () async => await launchUrl(Uri.parse("tel:1800123456")),
        ),
        TextButton.icon(
          icon: const Icon(Icons.language),
          label: const Text("Visit Postpartum Support Website"),
          onPressed: () async => await launchUrl(Uri.parse("https://postpartum.net")),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mental Wellness"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Daily Affirmation",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("\"$dailyAffirmation\"",
                      style:
                          const TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.purple)),
                  const Divider(height: 30),
                  const Text("How are you feeling today?",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildMoodSelector(),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: "Want to add something?",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _submitMood,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                    ),
                    child: const Text("Save Mood Entry"),
                  ),
                  const SizedBox(height: 30),
                  const Text("Your Mood Trend",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildMoodChart(),
                  const Divider(height: 30),
                  _buildGratitudeSection(),
                  const Divider(height: 30),
                  _buildBreathingWidget(),
                  const Divider(height: 30),
                  _buildEmergencyHelp(),
                ],
              ),
            ),
    );
  }
}
