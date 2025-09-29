import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher.dart' show LaunchMode;
import 'package:url_launcher/url_launcher_string.dart';
import '../../../services/firebase_service.dart';

class SleepTracker extends StatefulWidget {
  final String babyId;

  const SleepTracker({super.key, required this.babyId});

  @override
  State<SleepTracker> createState() => _SleepTrackerState();
}

class _SleepTrackerState extends State<SleepTracker> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isSleeping = false;
  DateTime? _sleepStart;
  String _sleepType = 'Nap'; // 'Nap' or 'Night'
  final TextEditingController _notesController = TextEditingController();

  // Audio player setup
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentTrackIndex = 0;
  double _volume = 0.5; // Track volume state

  final List<Map<String, String>> _playlist = [
    {
      'title': 'Gentle Rain',
      'url': 'https://www.zapsplat.com/wp-content/uploads/2015/sound-effects-14566.mp3',
    },
    {
      'title': 'White Noise',
      'url': 'https://www.zapsplat.com/wp-content/uploads/2015/sound-effects-baby-white-noise.mp3',
    },
    {
      'title': 'Soft Lullaby',
      'url': 'https://www.zapsplat.com/wp-content/uploads/2015/sound-effects-lullaby.mp3',
    },
    {
      'title': 'Ocean Waves',
      'url': 'https://www.zapsplat.com/wp-content/uploads/2015/sound-effects-ocean-waves.mp3',
    },
    {
      'title': 'Forest Sounds',
      'url': 'https://www.zapsplat.com/wp-content/uploads/2015/sound-effects-forest.mp3',
    },
    {
      'title': 'Spotify Lullabies',
      'url': 'https://open.spotify.com/playlist/37i9dQZF1DWVV27DiNWxkR',
    },
    {
      'title': 'Spotify Sleep Music',
      'url': 'https://open.spotify.com/playlist/37i9dQZF1DWYcDQ1hSjOpY',
    },
    {
      'title': 'YouTube Baby Sleep Music',
      'url': 'https://www.youtube.com/watch?v=1KaOrSuWZeM',
    },
    {
      'title': 'YouTube Relaxing Lullabies',
      'url': 'https://www.youtube.com/watch?v=2OEL4P1Rz04',
    },
  ];

  @override
  void dispose() {
    _audioPlayer.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<String> _getLoggedInParentName() async {
    final user = _auth.currentUser;
    if (user != null) {
      return user.displayName ?? user.email?.split('@')[0] ?? 'Parent';
    }
    return 'Parent';
  }

  Future<void> _startSleep() async {
    if (_isSleeping) return;
    setState(() {
      _sleepStart = DateTime.now();
      _isSleeping = true;
    });
  }

  Future<void> _endSleep() async {
    if (!_isSleeping || _sleepStart == null) return;

    try {
      final sleepEnd = DateTime.now();
      final notes = _notesController.text.trim();
      final parentName = await _getLoggedInParentName();

      await FirebaseService.addSleepLog(
        babyId: widget.babyId,
        startTime: _sleepStart!,
        endTime: sleepEnd,
        napOrNight: _sleepType,
        notes: notes,
        parent: parentName,
      );

      setState(() {
        _isSleeping = false;
        _sleepStart = null;
        _notesController.clear();
      });

      await _audioPlayer.stop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sleep log saved successfully!')),
        );
      }
    } catch (e) {
      print('Error saving sleep log: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving sleep log: $e')));
      }
    }
  }

  Future<void> _playMusic(int index) async {
    try {
      if (index < 0 || index >= _playlist.length) return;

      final url = _playlist[index]['url'];
      if (url == null || url.isEmpty) return;

      if (url == 'spotify') {
        // Open Spotify app or web player
        const spotifyUrl = 'https://open.spotify.com/search/lullaby';
        if (await canLaunchUrl(Uri.parse(spotifyUrl))) {
          await launchUrl(Uri.parse(spotifyUrl), mode: LaunchMode.externalApplication);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not open Spotify.'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
        return;
      }

      await _audioPlayer.setSource(UrlSource(url));
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.resume();
    } catch (e) {
      print('Error playing music: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error playing music: ${e.toString()}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _stopMusic() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print('Error stopping music: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error stopping music: ${e.toString()}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _nextTrack() async {
    setState(() {
      _currentTrackIndex = (_currentTrackIndex + 1) % _playlist.length;
    });
    await _playMusic(_currentTrackIndex);
  }

  Future<void> _prevTrack() async {
    setState(() {
      _currentTrackIndex =
          (_currentTrackIndex - 1 + _playlist.length) % _playlist.length;
    });
    await _playMusic(_currentTrackIndex);
  }

  Widget _buildSleepHistory() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getSleepLogs(widget.babyId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text('No sleep logs yet.');

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>?;
            if (data == null) {
              return const SizedBox.shrink(); // Skip if data is null
            }

            final startTs = data['startTime'] as Timestamp?;
            final endTs = data['endTime'] as Timestamp?;
            final startTime = startTs?.toDate();
            final endTime = endTs?.toDate();
            final duration = (startTime != null && endTime != null)
                ? endTime.difference(startTime)
                : null;

            final parent = data['parent'] as String? ?? 'Parent';
            final notes = data['notes'] as String? ?? '';
            final napOrNight = data['napOrNight'] as String? ?? 'Nap';

            final startStr = startTime != null
                ? DateFormat('dd MMM yyyy, hh:mm a').format(startTime)
                : 'Unknown';
            final endStr = endTime != null
                ? DateFormat('hh:mm a').format(endTime)
                : 'Unknown';

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: ListTile(
                leading: Icon(
                  napOrNight == 'Night'
                      ? Icons.nightlight_round
                      : Icons.bedtime,
                  color: Colors.blueAccent,
                  size: 32,
                ),
                title: Text('$napOrNight sleep by $parent'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$startStr - $endStr (${duration != null ? _formatDuration(duration) : 'N/A'})',
                    ),
                    if (notes.isNotEmpty) Text('Notes: $notes'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    return '${twoDigits(hours)}h ${twoDigits(minutes)}m';
  }

  @override
  Widget build(BuildContext context) {
    final currentTrackTitle = _playlist[_currentTrackIndex]['title']!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isSleeping ? 'Sleep in progress...' : 'Not sleeping',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _isSleeping ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          if (_isSleeping)
            Text(
              'Started at: ${DateFormat('dd MMM yyyy, hh:mm a').format(_sleepStart!)}',
              style: const TextStyle(fontSize: 16),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: Icon(_isSleeping ? Icons.stop : Icons.play_arrow),
                  label: Text(_isSleeping ? 'End Sleep' : 'Start Sleep'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isSleeping ? Colors.red : Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    if (_isSleeping) {
                      _endSleep();
                    } else {
                      _startSleep();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isSleeping) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Sleep Type',
                border: OutlineInputBorder(),
              ),
              value: _sleepType,
              items: const [
                DropdownMenuItem(value: 'Nap', child: Text('Nap')),
                DropdownMenuItem(value: 'Night', child: Text('Night Sleep')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _sleepType = val;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
          ],
          if (_isSleeping)
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
                hintText: 'Add any observations about the sleep...',
              ),
              maxLines: 2,
            ),
          const SizedBox(height: 20),
          if (_isSleeping)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text(
                      'Playing: $currentTrackTitle',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous),
                          onPressed: _prevTrack,
                        ),
                        IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: () => _playMusic(_currentTrackIndex),
                        ),
                        IconButton(
                          icon: const Icon(Icons.pause),
                          onPressed: () async {
                            try {
                              await _audioPlayer.pause();
                            } catch (e) {
                              print('Error pausing music: $e');
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next),
                          onPressed: _nextTrack,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.volume_down),
                        Expanded(
                          child: Slider(
                            min: 0,
                            max: 1,
                            divisions: 10,
                            value: _volume.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                _volume = value;
                              });
                              try {
                                _audioPlayer.setVolume(value);
                              } catch (e) {
                                print('Error setting volume: $e');
                              }
                            },
                          ),
                        ),
                        const Icon(Icons.volume_up),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const Divider(height: 40),
          const Text(
            'Sleep History',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildSleepHistory(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
