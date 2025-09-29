import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'exercises.dart';

class WeightTrackerPage extends StatefulWidget {
  const WeightTrackerPage({super.key});

  @override
  State<WeightTrackerPage> createState() => _WeightTrackerPageState();
}

class _WeightTrackerPageState extends State<WeightTrackerPage> {
  final TextEditingController _initialWeightController = TextEditingController();
  final TextEditingController _currentWeightController = TextEditingController();

  double? initialWeight;
  double? lastWeight;
  bool isLoading = true;

  List<Map<String, dynamic>> weightHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchWeightData();
  }

  Future<void> _fetchWeightData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('weightTracker');

      final initDoc = await docRef.doc('initial').get();
      if (initDoc.exists) {
        initialWeight = initDoc['initialWeight']?.toDouble();
      }

      final historySnapshot = await docRef.doc('history').collection('entries').orderBy('date', descending: true).get();
      weightHistory = historySnapshot.docs.map((doc) => doc.data()).toList();

      if (weightHistory.isNotEmpty) {
        lastWeight = weightHistory.first['weight']?.toDouble();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading weight data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _saveWeight() async {
    // Validate input
    if (_currentWeightController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your current weight')),
      );
      return;
    }

    if (initialWeight == null && _initialWeightController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set your initial weight first')),
      );
      return;
    }

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final docRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('weightTracker');

      // Save initial weight if not set
      if (initialWeight == null && _initialWeightController.text.isNotEmpty) {
        initialWeight = double.tryParse(_initialWeightController.text);
        if (initialWeight != null && initialWeight! > 0) {
          await docRef.doc('initial').set({'initialWeight': initialWeight});
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter a valid initial weight')),
          );
          return;
        }
      }

      // Save current weight
      final currentWeight = double.tryParse(_currentWeightController.text);
      if (currentWeight != null && currentWeight > 0) {
        await docRef.doc('history').collection('entries').add({
          'weight': currentWeight,
          'date': Timestamp.now(),
        });

        setState(() {
          lastWeight = currentWeight;
          weightHistory.insert(0, {'weight': currentWeight, 'date': Timestamp.now()});
        });

        // Clear the current weight controller after saving
        _currentWeightController.clear();
        _initialWeightController.clear();

        _showWeightFeedback(currentWeight);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter a valid weight')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving weight: $e')),
        );
      }
    }
  }

  void _showWeightFeedback(double currentWeight) {
    String message;
    Widget? action;

    if (initialWeight == null) {
      message = "Initial weight not set.";
    } else if (currentWeight > initialWeight!) {
      message = "You've gained some weight, which is perfectly normal during pregnancy 💗. Would you like to try some gentle exercises designed for moms?";
      action = TextButton(
        onPressed: () {
          Navigator.pop(context); // Close dialog first
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ExercisesForMomPage()));
        },
        style: TextButton.styleFrom(
          foregroundColor: Colors.purpleAccent,
          backgroundColor: Colors.purpleAccent.withValues(alpha: 0.1),
        ),
        child: const Text("View Exercises"),
      );
    } else if (currentWeight < initialWeight!) {
      message = "You're managing your weight well 👏. Keep eating healthy and taking care of yourself.";
    } else {
      message = "Your weight is stable 👍. Keep up the good work!";
    }

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Weight Feedback"),
          content: Text(message),
          actions: [
            if (action != null) action,
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  String formatDate(Timestamp timestamp) {
    return DateFormat('MMM dd, yyyy – hh:mm a').format(timestamp.toDate());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weight Tracker 💪"),
        backgroundColor: Colors.purpleAccent.withValues(alpha: 0.1),
        actions: [
          IconButton(
            icon: const Icon(Icons.fitness_center),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ExercisesForMomPage()));
            },
            tooltip: "View Exercises",
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (initialWeight == null) ...[
                      const Text("Set Initial Pregnancy Weight:", style: TextStyle(fontWeight: FontWeight.bold)),
                      TextField(
                        controller: _initialWeightController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          hintText: "Eg: 65.0",
                          border: OutlineInputBorder(),
                          suffixText: "kg",
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    const Text("Enter Your Current Weight:", style: TextStyle(fontWeight: FontWeight.bold)),
                    TextField(
                      controller: _currentWeightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        hintText: "Eg: 66.5",
                        border: OutlineInputBorder(),
                        suffixText: "kg",
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _saveWeight,
                        icon: const Icon(Icons.save),
                        label: const Text("Save Weight"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          backgroundColor: Colors.purpleAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Quick access to exercises
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const ExercisesForMomPage()));
                        },
                        icon: const Icon(Icons.fitness_center),
                        label: const Text("View Exercises"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.purpleAccent,
                          side: const BorderSide(color: Colors.purpleAccent),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text("📊 Weight History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    if (weightHistory.isEmpty)
                      const Text("No records yet.")
                    else
                      ListView.builder(
                        itemCount: weightHistory.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final record = weightHistory[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.monitor_weight, color: Colors.purpleAccent),
                              title: Text("${record['weight']} kg", style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(formatDate(record['date'])),
                              trailing: initialWeight != null 
                                ? Icon(
                                    record['weight'] > initialWeight! ? Icons.trending_up : Icons.trending_down,
                                    color: record['weight'] > initialWeight! ? Colors.orange : Colors.green,
                                  )
                                : null,
                            ),
                          );
                        },
                      )
                  ],
                ),
              ),
            ),
    );
  }
}
