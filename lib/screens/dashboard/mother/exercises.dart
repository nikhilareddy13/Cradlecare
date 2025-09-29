import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart'; // Add video_player package
import 'package:shared_preferences/shared_preferences.dart'; // For simple local caching
import 'package:flutter_tts/flutter_tts.dart'; // For audio-guided breathing
import 'dart:async';

class Exercise {
  final String id;
  final String title;
  final String description;
  final String videoUrl; // Could be network/local asset
  final String imageUrl; // Fallback image thumbnail
  final String category; // e.g. "Gentle Stretches"
  final String safetyTips;

  Exercise({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.imageUrl,
    required this.category,
    required this.safetyTips,
  });
}

class ExercisesForMomPage extends StatefulWidget {
  const ExercisesForMomPage({super.key});

  @override
  State<ExercisesForMomPage> createState() => _ExercisesForMomPageState();
}

class _ExercisesForMomPageState extends State<ExercisesForMomPage>
    with SingleTickerProviderStateMixin {
  // Mock exercise list - replace or extend with real data/fetch from backend
  final List<Exercise> _exercises = [
    Exercise(
      id: 'e1',
      title: 'Pelvic Floor Contractions',
      description:
          'Strengthen pelvic muscles with gentle contractions. Hold for 5 seconds, relax for 5 seconds. Repeat 10 times.',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      imageUrl:
          'https://cdn-icons-png.flaticon.com/512/3064/3064197.png', // example icon
      category: 'Pelvic Floor & Core',
      safetyTips: 'Avoid straining; stop if pain occurs.',
    ),
    Exercise(
      id: 'e2',
      title: 'Gentle Back Stretch',
      description:
          'Slowly arch your back upwards, hold for 3 seconds, then lower. Repeat 8 times.',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      imageUrl:
          'https://cdn-icons-png.flaticon.com/512/2921/2921822.png', // example icon
      category: 'Gentle Stretches',
      safetyTips:
          'Move slowly and avoid any sudden movements that cause pain.',
    ),
    // Add more exercises as needed...
  ];

  late TabController _tabController;
  final List<String> _categories = [
    'Gentle Stretches',
    'Pelvic Floor & Core',
    'Posture & Back Care',
    'Light Cardio & Balance',
    'Advanced Exercises',
  ];

  // Track completed exercises by their id
  Set<String> _completedExercises = {};

  // For motivational messages
  final List<String> _motivationalMessages = [
    "Great job! Keep going, mom! 💪",
    "Every step counts. You’re amazing! 🌸",
    "Consistency is key! Proud of you! 🎉",
    "Take it slow and steady. You got this! 💖",
  ];

  String _lastMotivation = '';

  // Video player related
  final Map<String, VideoPlayerController> _videoControllers = {};

  // Text-to-Speech for breathing
  late FlutterTts flutterTts;
  bool _isTtsPlaying = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length + 1, vsync: this);

    // Initialize TTS
    flutterTts = FlutterTts();

    // Load saved completion from local storage
    _loadCompletedExercises();

    // Initialize video controllers
    for (var ex in _exercises) {
      _videoControllers[ex.id] = VideoPlayerController.networkUrl(Uri.parse(ex.videoUrl))
        ..initialize().then((_) {
          setState(() {}); // Refresh to show video
        });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    flutterTts.stop();
    for (var controller in _videoControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCompletedExercises() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('completedExercises') ?? [];
    setState(() {
      _completedExercises = saved.toSet();
    });
  }

  Future<void> _saveCompletedExercises() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('completedExercises', _completedExercises.toList());
  }

  void _toggleExerciseComplete(String exerciseId) {
    setState(() {
      if (_completedExercises.contains(exerciseId)) {
        _completedExercises.remove(exerciseId);
      } else {
        _completedExercises.add(exerciseId);
        _lastMotivation =
            (_motivationalMessages..shuffle()).first; // Pick random message
        // Show snackbar with motivation
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_lastMotivation),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ));
      }
    });
    _saveCompletedExercises();
  }

  Widget _buildExerciseCard(Exercise ex) {
    final videoController = _videoControllers[ex.id];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ex.title,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.pinkAccent)),
              const SizedBox(height: 8),
              Text(ex.description, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              if (videoController != null && videoController.value.isInitialized)
                AspectRatio(
                  aspectRatio: videoController.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      VideoPlayer(videoController),
                      _ControlsOverlay(controller: videoController),
                      VideoProgressIndicator(videoController, allowScrubbing: true),
                    ],
                  ),
                )
              else
                Image.network(ex.imageUrl,
                    height: 180, width: double.infinity, fit: BoxFit.contain),
              const SizedBox(height: 12),
              Text('Safety Tips:', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(ex.safetyTips),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _completedExercises.contains(ex.id),
                    onChanged: (_) => _toggleExerciseComplete(ex.id),
                    activeColor: Colors.pinkAccent,
                  ),
                  const Text('Mark as Done', style: TextStyle(fontSize: 16)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioGuidedBreathing() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                "🧘 Audio-guided Breathing Exercise",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.pinkAccent),
              ),
              const SizedBox(height: 12),
              Text(
                _isTtsPlaying
                    ? "Breathe in... Hold... Breathe out... Repeat slowly."
                    : "Press play to start a relaxing breathing exercise.",
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: Icon(_isTtsPlaying ? Icons.stop : Icons.play_arrow),
                label: Text(_isTtsPlaying ? "Stop" : "Start"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (_isTtsPlaying) {
                    await flutterTts.stop();
                    setState(() {
                      _isTtsPlaying = false;
                    });
                  } else {
                    await flutterTts.setSpeechRate(0.5);
                    await flutterTts.speak(
                        "Breathe in... Hold... Breathe out... Repeat slowly.");
                    setState(() {
                      _isTtsPlaying = true;
                    });
                    flutterTts.setCompletionHandler(() {
                      setState(() {
                        _isTtsPlaying = false;
                      });
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Group exercises by category for tab views
    Map<String, List<Exercise>> categoryMap = {};
    for (var category in _categories) {
      categoryMap[category] =
          _exercises.where((ex) => ex.category == category).toList();
    }

    return DefaultTabController(
      length: _categories.length + 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Exercises for Mom"),
          backgroundColor: Colors.pinkAccent,
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              ..._categories.map((cat) => Tab(text: cat)),
              const Tab(icon: Icon(Icons.self_improvement), text: "Breathing"),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // Tabs for categories
            ..._categories.map((cat) {
              final exList = categoryMap[cat]!;
              if (exList.isEmpty) {
                return const Center(
                    child: Text("No exercises available in this category."));
              }
              return ListView.builder(
                itemCount: exList.length,
                itemBuilder: (context, index) {
                  final ex = exList[index];
                  return _buildExerciseCard(ex);
                },
              );
            }),
            // Breathing Tab
            _buildAudioGuidedBreathing(),
          ],
        ),
      ),
    );
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        controller.value.isPlaying ? controller.pause() : controller.play();
      },
      child: Stack(
        children: <Widget>[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            reverseDuration: const Duration(milliseconds: 300),
            child: controller.value.isPlaying
                ? const SizedBox.shrink()
                : Container(
                    color: Colors.black26,
                    child: const Center(
                      child: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 60.0,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
