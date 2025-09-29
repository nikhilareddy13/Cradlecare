import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CryAnalysisSettingsWidget extends StatefulWidget {
  const CryAnalysisSettingsWidget({super.key});

  @override
  State<CryAnalysisSettingsWidget> createState() =>
      _CryAnalysisSettingsWidgetState();
}

class _CryAnalysisSettingsWidgetState extends State<CryAnalysisSettingsWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Settings
  bool _enableNotifications = true;
  bool _enableVibration = true;
  bool _autoSaveRecordings = false;
  double _confidenceThreshold = 0.7;
  int _maxRecordingDuration = 30; // seconds
  String _preferredLanguage = 'English';
  bool _enableAdvancedAnalysis = true;
  bool _shareDataForResearch = false;

  // Statistics
  int _totalAnalyses = 0;
  Map<String, int> _cryTypeStats = {};
  double _averageConfidence = 0.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadStatistics();
  }

  Future<void> _loadSettings() async {
    try {
      final uid = _auth.currentUser!.uid;
      // Load from Firebase (cloud settings) only
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('cryAnalysis')
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _enableNotifications =
              data['enableNotifications'] ?? _enableNotifications;
          _enableVibration = data['enableVibration'] ?? _enableVibration;
          _autoSaveRecordings =
              data['autoSaveRecordings'] ?? _autoSaveRecordings;
          _confidenceThreshold =
              (data['confidenceThreshold'] ?? _confidenceThreshold).toDouble();
          _maxRecordingDuration =
              data['maxRecordingDuration'] ?? _maxRecordingDuration;
          _preferredLanguage = data['preferredLanguage'] ?? _preferredLanguage;
          _enableAdvancedAnalysis =
              data['enableAdvancedAnalysis'] ?? _enableAdvancedAnalysis;
          _shareDataForResearch =
              data['shareDataForResearch'] ?? _shareDataForResearch;
        });
      }
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final uid = _auth.currentUser!.uid;
      // Save to Firebase only
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('cryAnalysis')
          .set({
            'enableNotifications': _enableNotifications,
            'enableVibration': _enableVibration,
            'autoSaveRecordings': _autoSaveRecordings,
            'confidenceThreshold': _confidenceThreshold,
            'maxRecordingDuration': _maxRecordingDuration,
            'preferredLanguage': _preferredLanguage,
            'enableAdvancedAnalysis': _enableAdvancedAnalysis,
            'shareDataForResearch': _shareDataForResearch,
            'lastUpdated': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving settings: $e')));
      }
    }
  }

  Future<void> _loadStatistics() async {
    try {
      final uid = _auth.currentUser!.uid;
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('cryAnalysis')
          .get();

      if (snapshot.docs.isNotEmpty) {
        final stats = <String, int>{};
        double totalConfidence = 0;

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final type = data['type'] as String? ?? 'Unknown';
          final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;

          stats[type] = (stats[type] ?? 0) + 1;
          totalConfidence += confidence;
        }

        setState(() {
          _totalAnalyses = snapshot.docs.length;
          _cryTypeStats = stats;
          _averageConfidence = _totalAnalyses > 0
              ? totalConfidence / _totalAnalyses
              : 0.0;
        });
      }
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to clear all cry analysis data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Clear All',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final uid = _auth.currentUser!.uid;
        final batch = _firestore.batch();

        // Get all cry analysis documents
        final snapshot = await _firestore
            .collection('users')
            .doc(uid)
            .collection('cryAnalysis')
            .get();

        // Delete all documents
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }

        await batch.commit();

        // Reset statistics
        setState(() {
          _totalAnalyses = 0;
          _cryTypeStats.clear();
          _averageConfidence = 0.0;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All cry analysis data cleared successfully!'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error clearing data: $e')));
        }
      }
    }
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analysis Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Notifications
        SwitchListTile(
          title: const Text('Enable Notifications'),
          subtitle: const Text('Get notified when analysis is complete'),
          value: _enableNotifications,
          onChanged: (value) {
            setState(() {
              _enableNotifications = value;
            });
            _saveSettings();
          },
        ),

        // Vibration
        SwitchListTile(
          title: const Text('Enable Vibration'),
          subtitle: const Text('Vibrate when recording starts/stops'),
          value: _enableVibration,
          onChanged: (value) {
            setState(() {
              _enableVibration = value;
            });
            _saveSettings();
          },
        ),

        // Auto-save recordings
        SwitchListTile(
          title: const Text('Auto-save Recordings'),
          subtitle: const Text('Automatically save audio recordings'),
          value: _autoSaveRecordings,
          onChanged: (value) {
            setState(() {
              _autoSaveRecordings = value;
            });
            _saveSettings();
          },
        ),

        // Advanced analysis
        SwitchListTile(
          title: const Text('Advanced Analysis'),
          subtitle: const Text('Use enhanced audio processing features'),
          value: _enableAdvancedAnalysis,
          onChanged: (value) {
            setState(() {
              _enableAdvancedAnalysis = value;
            });
            _saveSettings();
          },
        ),

        const SizedBox(height: 16),

        // Confidence threshold
        ListTile(
          title: const Text('Confidence Threshold'),
          subtitle: Text(
            'Minimum confidence: ${(_confidenceThreshold * 100).toInt()}%',
          ),
          trailing: SizedBox(
            width: 150,
            child: Slider(
              value: _confidenceThreshold,
              min: 0.5,
              max: 0.95,
              divisions: 9,
              onChanged: (value) {
                setState(() {
                  _confidenceThreshold = value;
                });
              },
              onChangeEnd: (value) => _saveSettings(),
            ),
          ),
        ),

        // Max recording duration
        ListTile(
          title: const Text('Max Recording Duration'),
          subtitle: Text('Maximum: $_maxRecordingDuration seconds'),
          trailing: SizedBox(
            width: 150,
            child: Slider(
              value: _maxRecordingDuration.toDouble(),
              min: 10,
              max: 60,
              divisions: 10,
              onChanged: (value) {
                setState(() {
                  _maxRecordingDuration = value.toInt();
                });
              },
              onChangeEnd: (value) => _saveSettings(),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Language selection
        ListTile(
          title: const Text('Preferred Language'),
          subtitle: Text(_preferredLanguage),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => _showLanguageSelector(),
        ),

        const SizedBox(height: 16),

        // Research data sharing
        SwitchListTile(
          title: const Text('Share Data for Research'),
          subtitle: const Text('Help improve cry analysis (anonymous)'),
          value: _shareDataForResearch,
          onChanged: (value) {
            setState(() {
              _shareDataForResearch = value;
            });
            _saveSettings();
          },
        ),
      ],
    );
  }

  Widget _buildStatisticsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Usage Statistics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Total analyses
        Card(
          child: ListTile(
            leading: const Icon(Icons.analytics, color: Colors.blue),
            title: const Text('Total Analyses'),
            trailing: Text(
              '$_totalAnalyses',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        // Average confidence
        Card(
          child: ListTile(
            leading: const Icon(Icons.trending_up, color: Colors.green),
            title: const Text('Average Confidence'),
            trailing: Text(
              '${(_averageConfidence * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Cry type breakdown
        if (_cryTypeStats.isNotEmpty) ...[
          const Text(
            'Cry Type Breakdown',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ..._cryTypeStats.entries.map(
            (entry) => Card(
              child: ListTile(
                leading: Icon(
                  _getCryTypeIcon(entry.key),
                  color: _getCryTypeColor(entry.key),
                ),
                title: Text(entry.key),
                trailing: Text(
                  '${entry.value}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Export data
        Card(
          child: ListTile(
            leading: const Icon(Icons.download, color: Colors.blue),
            title: const Text('Export Data'),
            subtitle: const Text('Download your cry analysis history'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _exportData(),
          ),
        ),

        // Clear all data
        Card(
          child: ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Clear All Data'),
            subtitle: const Text('Permanently delete all cry analysis data'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _clearAllData(),
          ),
        ),

        // Help & Support
        Card(
          child: ListTile(
            leading: const Icon(Icons.help, color: Colors.orange),
            title: const Text('Help & Support'),
            subtitle: const Text('Learn more about cry analysis'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showHelpDialog(),
          ),
        ),
      ],
    );
  }

  void _showLanguageSelector() {
    final languages = [
      'English',
      'Spanish',
      'French',
      'German',
      'Italian',
      'Portuguese',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages
              .map(
                (lang) => RadioListTile<String>(
                  title: Text(lang),
                  value: lang,
                  groupValue: _preferredLanguage,
                  onChanged: (value) {
                    setState(() {
                      _preferredLanguage = value!;
                    });
                    _saveSettings();
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    // TODO: Implement data export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon!')),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cry Analysis Help'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How to use Cry Analysis:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('1. Tap the microphone button when baby is crying'),
              Text('2. Record for at least 2 seconds'),
              Text('3. Wait for analysis results'),
              Text('4. Follow the recommendations provided'),
              SizedBox(height: 16),
              Text(
                'Tips for better accuracy:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Record in a quiet environment'),
              Text('• Hold device close to baby (but safely)'),
              Text('• Record the full cry, not just parts'),
              Text('• Use consistently for pattern learning'),
              SizedBox(height: 16),
              Text('Remember:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'This tool assists but doesn\'t replace parental instinct or medical advice.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Color _getCryTypeColor(String type) {
    switch (type) {
      case 'Hunger':
        return Colors.orange;
      case 'Discomfort/Pain':
        return Colors.red;
      case 'Tiredness':
        return Colors.blue;
      case 'Need for Attention':
        return Colors.green;
      case 'Overstimulation':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCryTypeIcon(String type) {
    switch (type) {
      case 'Hunger':
        return Icons.restaurant;
      case 'Discomfort/Pain':
        return Icons.healing;
      case 'Tiredness':
        return Icons.bedtime;
      case 'Need for Attention':
        return Icons.favorite;
      case 'Overstimulation':
        return Icons.volume_off;
      default:
        return Icons.child_care;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.pinkAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.pinkAccent,
            tabs: [
              Tab(icon: Icon(Icons.settings), text: 'Settings'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Statistics'),
              Tab(icon: Icon(Icons.more_horiz), text: 'Actions'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildSettingsSection(),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildStatisticsSection(),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildActionsSection(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
