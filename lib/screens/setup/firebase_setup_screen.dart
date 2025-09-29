import 'package:flutter/material.dart';
import '../../services/firebase_initializer.dart';

class FirebaseSetupScreen extends StatefulWidget {
  const FirebaseSetupScreen({super.key});

  @override
  State<FirebaseSetupScreen> createState() => _FirebaseSetupScreenState();
}

class _FirebaseSetupScreenState extends State<FirebaseSetupScreen> {
  bool _isInitializing = false;
  bool _isInitialized = false;
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _checkIfInitialized();
  }

  Future<void> _checkIfInitialized() async {
    final initialized = await FirebaseInitializer.isInitialized();
    setState(() {
      _isInitialized = initialized;
    });
  }

  Future<void> _initializeFirebase() async {
    setState(() {
      _isInitializing = true;
      _logs.clear();
    });

    try {
      // Add log messages
      _addLog('🔥 Starting Firebase initialization...');

      await FirebaseInitializer.fullInitialization();

      _addLog('✅ Firebase initialization completed successfully!');

      setState(() {
        _isInitialized = true;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Firebase setup completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _addLog('❌ Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Setup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  void _addLog(String message) {
    setState(() {
      _logs.add(message);
    });
  }

  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Warning'),
        content: const Text(
          'This will delete ALL data in Firebase. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseInitializer.resetAllData();
        setState(() {
          _isInitialized = false;
          _logs.clear();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All data reset successfully!'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reset failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Setup'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isInitialized ? Icons.check_circle : Icons.settings,
                      size: 64,
                      color: _isInitialized ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isInitialized
                          ? 'Firebase is Ready!'
                          : 'Firebase Setup Required',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isInitialized
                          ? 'Your Firebase database is set up and ready to use.'
                          : 'Click the button below to set up your Firebase database with all required collections and sample data.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Setup Button
            ElevatedButton.icon(
              onPressed: _isInitializing ? null : _initializeFirebase,
              icon: _isInitializing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.rocket_launch),
              label: Text(
                _isInitializing ? 'Setting up...' : 'Initialize Firebase',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 10),

            // Reset Button (only show if initialized)
            if (_isInitialized)
              ElevatedButton.icon(
                onPressed: _resetData,
                icon: const Icon(Icons.delete_forever),
                label: const Text('Reset All Data'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

            const SizedBox(height: 20),

            // What will be created section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What will be created:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _SetupItem(
                      icon: Icons.people,
                      title: 'Users Collection',
                      description:
                          'User profiles, weight tracking, medications, mood journal',
                    ),
                    const _SetupItem(
                      icon: Icons.baby_changing_station,
                      title: 'Babies Collection',
                      description:
                          'Baby profiles, growth tracking, vaccinations, milestones',
                    ),
                    const _SetupItem(
                      icon: Icons.bedtime,
                      title: 'Sleep & Feeding Logs',
                      description:
                          'Sleep patterns, feeding schedules, medical records',
                    ),
                    const _SetupItem(
                      icon: Icons.note,
                      title: 'Shared Collections',
                      description:
                          'Notes, todos, reminders, shopping lists, photos',
                    ),
                    const _SetupItem(
                      icon: Icons.folder,
                      title: 'Storage Structure',
                      description: 'Organized folders for photos and documents',
                    ),
                    const _SetupItem(
                      icon: Icons.data_object,
                      title: 'Sample Data',
                      description: 'Example entries to get you started',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Logs section
            if (_logs.isNotEmpty)
              Expanded(
                child: Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Setup Logs:',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16.0),
                          margin: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _logs
                                  .map(
                                    (log) => Text(
                                      log,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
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
}

class _SetupItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _SetupItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
