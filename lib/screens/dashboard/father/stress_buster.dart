import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class StressBusterPage extends StatefulWidget {
  const StressBusterPage({super.key});

  @override
  State<StressBusterPage> createState() => _StressBusterPageState();
}

class _StressBusterPageState extends State<StressBusterPage>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;
  bool _isBreathing = false;
  int _breathingCycle = 0;
  String _breathingPhase = 'Tap to start';

  final List<String> _motivationalQuotes = [
    "Being a dad is the greatest adventure you'll ever embark on.",
    "Your presence is the greatest present you can give your child.",
    "Every day with your child is a new opportunity to be amazing.",
    "You're not just raising a child, you're raising a future adult.",
    "The days are long, but the years are short. Cherish every moment.",
    "Your love and guidance shape tomorrow's leaders.",
    "Being a father is about being present, not perfect.",
    "Your child doesn't need a perfect dad, they need a loving one.",
    "Every challenge you face as a dad makes you stronger.",
    "You're doing better than you think you are.",
  ];

  final List<Map<String, dynamic>> _stressReliefActivities = [
    {
      'title': '5-Minute Meditation',
      'description': 'Quick mindfulness exercise to center yourself',
      'icon': Icons.self_improvement,
      'color': Colors.purple,
      'duration': '5 min',
    },
    {
      'title': 'Deep Breathing',
      'description': 'Guided breathing exercise to reduce stress',
      'icon': Icons.air,
      'color': Colors.blue,
      'duration': '3 min',
    },
    {
      'title': 'Quick Walk',
      'description': 'Step outside for fresh air and movement',
      'icon': Icons.directions_walk,
      'color': Colors.green,
      'duration': '10 min',
    },
    {
      'title': 'Gratitude Moment',
      'description': 'Think of 3 things you\'re grateful for today',
      'icon': Icons.favorite,
      'color': Colors.red,
      'duration': '2 min',
    },
    {
      'title': 'Stretch Break',
      'description': 'Simple stretches to release tension',
      'icon': Icons.accessibility_new,
      'color': Colors.orange,
      'duration': '5 min',
    },
    {
      'title': 'Listen to Music',
      'description': 'Play your favorite calming songs',
      'icon': Icons.music_note,
      'color': Colors.indigo,
      'duration': '10 min',
    },
  ];

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _breathingAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _breathingController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _breathingPhase = 'Exhale slowly...';
        });
        _breathingController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _breathingCycle++;
          _breathingPhase = 'Inhale deeply...';
        });
        if (_isBreathing && _breathingCycle < 5) {
          _breathingController.forward();
        } else if (_breathingCycle >= 5) {
          _stopBreathing();
        }
      }
    });
  }

  void _startBreathing() {
    setState(() {
      _isBreathing = true;
      _breathingCycle = 0;
      _breathingPhase = 'Inhale deeply...';
    });
    _breathingController.forward();
  }

  void _stopBreathing() {
    setState(() {
      _isBreathing = false;
      _breathingPhase = _breathingCycle >= 5
          ? 'Great job! You completed 5 cycles'
          : 'Tap to start';
      _breathingCycle = 0;
    });
    _breathingController.reset();
  }

  String _getRandomQuote() {
    final random = Random();
    return _motivationalQuotes[random.nextInt(_motivationalQuotes.length)];
  }

  void _startActivity(Map<String, dynamic> activity) {
    final title = activity['title'] as String;

    switch (title) {
      case '5-Minute Meditation':
        _showMeditationDialog();
        break;
      case 'Deep Breathing':
        _startBreathingExercise();
        break;
      case 'Quick Walk':
        _showWalkDialog();
        break;
      case 'Gratitude Moment':
        _showGratitudeDialog();
        break;
      case 'Stretch Break':
        _showStretchDialog();
        break;
      case 'Listen to Music':
        _showMusicDialog();
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Starting $title...'),
            backgroundColor: Colors.green,
          ),
        );
    }
  }

  void _showMeditationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('5-Minute Meditation'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.self_improvement, size: 64, color: Colors.purple),
            SizedBox(height: 16),
            Text(
              'Find a quiet place, sit comfortably, and focus on your breathing. '
              'Let thoughts come and go without judgment. '
              'This meditation will help you center yourself.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startMeditationTimer();
            },
            child: const Text('Start Now'),
          ),
        ],
      ),
    );
  }

  void _startMeditationTimer() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const MeditationTimerDialog(),
    );
  }

  void _startBreathingExercise() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deep Breathing Exercise'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.air, size: 64, color: Colors.blue),
            SizedBox(height: 16),
            Text(
              'Follow this simple breathing pattern:\n\n'
              '1. Breathe in slowly for 4 counts\n'
              '2. Hold your breath for 4 counts\n'
              '3. Breathe out slowly for 6 counts\n'
              '4. Repeat 5-10 times\n\n'
              'This helps activate your body\'s relaxation response.',
              textAlign: TextAlign.left,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startBreathing();
            },
            child: const Text('Start Exercise'),
          ),
        ],
      ),
    );
  }

  void _showWalkDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick Walk'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_walk, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Step outside for some fresh air and light movement. '
              'Even a 10-minute walk can help reduce stress and clear your mind.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enjoy your walk! Come back refreshed.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Going Now'),
          ),
        ],
      ),
    );
  }

  void _showGratitudeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gratitude Moment'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Take a moment to think of 3 things you\'re grateful for today. '
              'It could be your family, your health, or even small moments of joy.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Gratitude practiced! You\'re amazing.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showStretchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stretch Break'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.accessibility_new, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'Simple stretches:\n'
              '• Neck rolls (5 each direction)\n'
              '• Shoulder shrugs (10 times)\n'
              '• Arm circles (10 each direction)\n'
              '• Touch your toes (hold 10 seconds)',
              textAlign: TextAlign.left,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Great stretching! Your body thanks you.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Completed'),
          ),
        ],
      ),
    );
  }

  void _showMusicDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Listen to Music'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.music_note, size: 64, color: Colors.indigo),
            SizedBox(height: 16),
            Text(
              'Put on your favorite calming music or nature sounds. '
              'Close your eyes and let the music wash away your stress.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enjoy the music! Let it soothe your soul.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Playing Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress Buster'),
        backgroundColor: Colors.teal.shade600,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Motivational Quote Card
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal.shade400, Colors.teal.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.format_quote,
                      size: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getRandomQuote(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.teal.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('New Quote'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Breathing Exercise Card
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade100, Colors.blue.shade200],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Breathing Exercise',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _isBreathing ? _stopBreathing : _startBreathing,
                      child: AnimatedBuilder(
                        animation: _breathingAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _breathingAnimation.value,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.blue.shade300,
                                    Colors.blue.shade600,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.air,
                                size: 50,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _breathingPhase,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                      ),
                    ),
                    if (_isBreathing) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Cycle ${_breathingCycle + 1} of 5',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Quick Activities Section
            const Text(
              'Quick Stress Relief Activities',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: _stressReliefActivities.length,
              itemBuilder: (context, index) {
                final activity = _stressReliefActivities[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () => _startActivity(activity),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (activity['color'] as MaterialColor)[100]!,
                            (activity['color'] as MaterialColor)[200]!,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            activity['icon'],
                            size: 40,
                            color: activity['color'],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            activity['title'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: activity['color'],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activity['duration'],
                            style: TextStyle(
                              fontSize: 12,
                              color: (activity['color'] as MaterialColor)[700]!,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            activity['description'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Emergency Support Card
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red.shade100, Colors.red.shade200],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.support_agent,
                      size: 40,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Need More Support?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Remember, it\'s okay to ask for help. You\'re not alone in this journey.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Navigate to emotional support or contact resources
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.favorite),
                      label: const Text('Get Emotional Support'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }
}

class MeditationTimerDialog extends StatefulWidget {
  const MeditationTimerDialog({super.key});

  @override
  State<MeditationTimerDialog> createState() => _MeditationTimerDialogState();
}

class _MeditationTimerDialogState extends State<MeditationTimerDialog> {
  int _remainingSeconds = 300; // 5 minutes
  Timer? _timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _isRunning = false;
          _showCompletionDialog();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resumeTimer() {
    _startTimer();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Meditation Complete!'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Congratulations! You\'ve completed your 5-minute meditation. '
              'How do you feel?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close completion dialog
              Navigator.pop(context); // Close timer dialog
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('5-Minute Meditation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.self_improvement, size: 80, color: Colors.purple),
          const SizedBox(height: 20),
          Text(
            _formatTime(_remainingSeconds),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Focus on your breathing. Let thoughts come and go naturally.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _isRunning ? _pauseTimer : _resumeTimer,
                child: Text(_isRunning ? 'Pause' : 'Resume'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Stop'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
