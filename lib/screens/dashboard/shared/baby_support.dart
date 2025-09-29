// baby_support.dart - Baby Support & Reactions Widget

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';

class InstantBabyReactionsWidget extends StatefulWidget {
  final String babyId;

  const InstantBabyReactionsWidget({super.key, required this.babyId});

  @override
  State<InstantBabyReactionsWidget> createState() =>
      _InstantBabyReactionsWidgetState();
}

class _InstantBabyReactionsWidgetState
    extends State<InstantBabyReactionsWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _searchTerm = '';
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Feeding',
    'Sleep',
    'Health',
    'Behavior',
    'Development',
    'Safety',
    'Emergency',
  ];

  Set<String> _favorites = {};
  Map<String, String> _personalNotes = {}; // docId -> note text

  late String _userId;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _userId = _auth.currentUser!.uid;
    _loadUserData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final favDoc = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('user_preferences')
          .doc(_userId)
          .collection('favorites')
          .get();
      final noteDocs = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('user_preferences')
          .doc(_userId)
          .collection('reactionNotes')
          .get();

      if (mounted) {
        setState(() {
          _favorites = favDoc.docs.map((d) => d.id).toSet();
          _personalNotes = {
            for (var doc in noteDocs.docs) doc.id: (doc.data()['note'] ?? ''),
          };
        });
      }
    } catch (e) {
      // Fallback: Load from SharedPreferences
    }
  }

  Future<List<Map<String, dynamic>>> _loadBabyReactions() async {
    try {
      // Try to load from Firestore first
      final snapshot = await _firestore.collection('baby_reactions').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
      }
    } catch (e) {
      // If Firestore fails, use fallback data
      print('Failed to load from Firestore: $e');
    }

    // Return fallback data
    return _getFallbackReactions();
  }

  List<Map<String, dynamic>> _getFallbackReactions() {
    return [
      {
        'id': 'crying_1',
        'title': 'Baby is Crying Continuously',
        'category': 'Behavior',
        'summary': 'Your baby has been crying for more than 10 minutes',
        'detailed_solution':
            'Check if baby is hungry, needs diaper change, is too hot/cold, or needs comfort. Try swaddling, gentle rocking, or white noise.',
        'emergency': false,
        'mediaUrls': [],
      },
      {
        'id': 'feeding_1',
        'title': 'Baby Refuses to Feed',
        'category': 'Feeding',
        'summary': 'Baby is turning away from bottle or breast',
        'detailed_solution':
            'Check if baby is actually hungry, try different feeding positions, ensure milk temperature is appropriate, or consult pediatrician if persistent.',
        'emergency': false,
        'mediaUrls': [],
      },
      {
        'id': 'sleep_1',
        'title': 'Baby Won\'t Sleep',
        'category': 'Sleep',
        'summary': 'Baby is having trouble falling asleep or staying asleep',
        'detailed_solution':
            'Create a calm environment, check diaper, ensure baby isn\'t overtired, try gentle rocking or singing, maintain consistent bedtime routine.',
        'emergency': false,
        'mediaUrls': [],
      },
      {
        'id': 'health_1',
        'title': 'Baby Has Fever',
        'category': 'Health',
        'summary': 'Baby\'s temperature is above normal',
        'detailed_solution':
            'Monitor temperature regularly, keep baby hydrated, dress lightly, contact pediatrician if fever persists or baby shows other symptoms.',
        'emergency': true,
        'mediaUrls': [],
      },
      {
        'id': 'development_1',
        'title': 'Baby Not Meeting Milestones',
        'category': 'Development',
        'summary': 'Concerns about baby\'s developmental progress',
        'detailed_solution':
            'Every baby develops at their own pace. Provide plenty of interaction, tummy time, and stimulation. Consult pediatrician if you have concerns.',
        'emergency': false,
        'mediaUrls': [],
      },
    ];
  }

  Future<void> _toggleFavorite(String docId) async {
    try {
      final favRef = _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('user_preferences')
          .doc(_userId)
          .collection('favorites')
          .doc(docId);
      if (_favorites.contains(docId)) {
        await favRef.delete();
        if (mounted) {
          setState(() {
            _favorites.remove(docId);
          });
        }
      } else {
        await favRef.set({'addedAt': FieldValue.serverTimestamp()});
        if (mounted) {
          setState(() {
            _favorites.add(docId);
          });
        }
      }
    } catch (e) {
      // Fallback to SharedPreferences
    }
  }

  Future<void> _saveNote(String docId, String note) async {
    try {
      final noteRef = _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('user_preferences')
          .doc(_userId)
          .collection('reactionNotes')
          .doc(docId);
      await noteRef.set({
        'note': note,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        setState(() {
          _personalNotes[docId] = note;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving note: $e')));
      }
    }
  }

  void _showNoteEditor(String docId, String currentNote) {
    final controller = TextEditingController(text: currentNote);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add/Edit Personal Note'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Add your note here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _saveNote(docId, controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red.shade700),
            const SizedBox(width: 8),
            const Text('Emergency Assistance'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This appears to be an emergency situation.'),
            const SizedBox(height: 16),
            const Text('Immediate actions:'),
            const SizedBox(height: 8),
            const Text('• Call emergency services (911)'),
            const Text('• Contact your pediatrician'),
            const Text('• Stay calm and follow emergency protocols'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final uri = Uri.parse('tel:911');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Unable to make call. Please dial 911 manually.',
                      ),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.phone),
            label: const Text('Call 911'),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaCarousel(List<dynamic>? mediaUrls) {
    if (mediaUrls == null || mediaUrls.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mediaUrls.length,
        itemBuilder: (context, index) {
          final url = mediaUrls[index];
          final isVideo =
              url.toString().toLowerCase().endsWith('.mp4') ||
              url.toString().toLowerCase().endsWith('.mov') ||
              url.toString().toLowerCase().endsWith('.avi') ||
              url.toString().toLowerCase().endsWith('.wmv');

          if (isVideo) {
            return Padding(
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 250,
                child: VideoPlayerWidget(videoUrl: url),
              ),
            );
          } else {
            return Padding(
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  width: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 250,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.broken_image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 250,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildReactionCard(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    final title = data['title'] ?? 'Untitled';
    final category = data['category'] ?? 'General';
    final summary = data['summary'] ?? '';
    final details = data['detailed_solution'] ?? '';
    final emergency = data['emergency'] ?? false;
    final mediaUrls = data['mediaUrls'] as List<dynamic>?;

    if (_selectedCategory != 'All' && category != _selectedCategory)
      return const SizedBox.shrink();
    if (_searchTerm.isNotEmpty &&
        !title.toLowerCase().contains(_searchTerm.toLowerCase()) &&
        !summary.toLowerCase().contains(_searchTerm.toLowerCase()) &&
        !details.toLowerCase().contains(_searchTerm.toLowerCase())) {
      return const SizedBox.shrink();
    }

    final isFav = _favorites.contains(doc.id);
    final userNote = _personalNotes[doc.id] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: ExpansionTile(
        leading: emergency
            ? Icon(
                Icons.warning_amber_rounded,
                color: Colors.red.shade700,
                size: 32,
              )
            : Icon(
                Icons.baby_changing_station,
                color: Colors.pinkAccent,
                size: 32,
              ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          if (emergency)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '⚠️ Emergency Action Required!',
                style: TextStyle(
                  color: Colors.red.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Text(details),
          const SizedBox(height: 8),
          _buildMediaCarousel(mediaUrls),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.pinkAccent,
                ),
                onPressed: () => _toggleFavorite(doc.id),
                tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
              ),
              IconButton(
                icon: const Icon(Icons.note_add, color: Colors.blueAccent),
                onPressed: () => _showNoteEditor(doc.id, userNote),
                tooltip: 'Add/Edit Personal Note',
              ),
              const Spacer(),
              if (emergency)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showEmergencyDialog(context),
                    icon: const Icon(Icons.local_hospital),
                    label: const Text('Emergency Action'),
                  ),
                ),
            ],
          ),
          if (userNote.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your Note: $userNote',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReactionCardFromData(Map<String, dynamic> data) {
    final title = data['title'] ?? 'Untitled';
    final category = data['category'] ?? 'General';
    final summary = data['summary'] ?? '';
    final details = data['detailed_solution'] ?? '';
    final emergency = data['emergency'] ?? false;
    final mediaUrls = data['mediaUrls'] as List<dynamic>?;
    final docId = data['id'] ?? '';

    final isFav = _favorites.contains(docId);
    final userNote = _personalNotes[docId] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: ExpansionTile(
        leading: emergency
            ? Icon(
                Icons.warning_amber_rounded,
                color: Colors.red.shade700,
                size: 32,
              )
            : Icon(
                Icons.baby_changing_station,
                color: Colors.pinkAccent,
                size: 32,
              ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          if (emergency)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '⚠️ Emergency Action Required!',
                style: TextStyle(
                  color: Colors.red.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Text(details),
          const SizedBox(height: 8),
          _buildMediaCarousel(mediaUrls),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.pinkAccent,
                ),
                onPressed: () => _toggleFavorite(docId),
                tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
              ),
              IconButton(
                icon: const Icon(Icons.note_add, color: Colors.blueAccent),
                onPressed: () => _showNoteEditor(docId, userNote),
                tooltip: 'Add/Edit Personal Note',
              ),
              const Spacer(),
              if (emergency)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showEmergencyDialog(context),
                    icon: const Icon(Icons.local_hospital),
                    label: const Text('Emergency Action'),
                  ),
                ),
            ],
          ),
          if (userNote.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your Note: $userNote',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search & filter bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search baby reactions...',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchTerm.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchTerm = '';
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchTerm = val;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _selectedCategory,
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCategory = val;
                    });
                  }
                },
              ),
            ],
          ),
        ),

        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _loadBabyReactions(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text('Error loading reactions: ${snapshot.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => setState(() {}),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final reactions = snapshot.data!;

              // If no data exists, show a message
              if (reactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.baby_changing_station,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No baby reaction data available',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Baby reaction guides will appear here once data is added',
                        style: TextStyle(color: Colors.grey.shade500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              final filteredReactions = reactions.where((data) {
                final cat = data['category'] ?? '';
                final title = data['title'] ?? '';
                final summary = data['summary'] ?? '';
                final details = data['detailed_solution'] ?? '';

                final matchCategory =
                    _selectedCategory == 'All' || cat == _selectedCategory;
                final matchSearch =
                    _searchTerm.isEmpty ||
                    title.toLowerCase().contains(_searchTerm.toLowerCase()) ||
                    summary.toLowerCase().contains(_searchTerm.toLowerCase()) ||
                    details.toLowerCase().contains(_searchTerm.toLowerCase());

                return matchCategory && matchSearch;
              }).toList();

              if (filteredReactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchTerm.isNotEmpty
                            ? 'No reactions found for "$_searchTerm"'
                            : 'No reactions found in $_selectedCategory category',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _searchTerm = '';
                            _selectedCategory = 'All';
                          });
                        },
                        child: const Text('Clear Filters'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await _loadUserData();
                  setState(() {});
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredReactions.length,
                  itemBuilder: (context, index) =>
                      _buildReactionCardFromData(filteredReactions[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _hasError = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  Future<void> _initializeController() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _controller.initialize();

      if (mounted) {
        setState(() {
          _initialized = true;
        });
        _controller.setLooping(true);
        _controller.addListener(_videoListener);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) {
      setState(() {
        _isPlaying = _controller.value.isPlaying;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.pause();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 40, color: Colors.red),
              SizedBox(height: 8),
              Text('Video failed to load', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      );
    }

    if (!_initialized) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _isPlaying ? _controller.pause() : _controller.play();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
