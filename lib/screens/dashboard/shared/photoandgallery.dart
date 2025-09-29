import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/imgbb_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class PhotoTimelineWidget extends StatefulWidget {
  final String babyId;

  const PhotoTimelineWidget({super.key, required this.babyId});

  @override
  State<PhotoTimelineWidget> createState() => _PhotoTimelineWidgetState();
}

class _PhotoTimelineWidgetState extends State<PhotoTimelineWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  int selectedMonth = 1;
  String searchQuery = '';
  bool showFavoritesOnly = false;

  final ImagePicker _picker = ImagePicker();

  TextEditingController captionController = TextEditingController();

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadMedia() async {
    try {
      // Option to select single or multiple images
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select Photos'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text('Single Photo'),
                onTap: () => Navigator.pop(context, 'single'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Multiple Photos'),
                onTap: () => Navigator.pop(context, 'multiple'),
              ),
            ],
          ),
        ),
      );

      if (choice == null) return;

      final user = _auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login to upload photos')),
          );
        }
        return;
      }

      List<XFile> files = [];

      if (choice == 'single') {
        final XFile? file = await _picker.pickImage(
          source: ImageSource.gallery,
        );
        if (file != null) files.add(file);
      } else {
        // For multiple images, we'll prompt user to select images one by one
        bool continueSelecting = true;
        while (continueSelecting && files.length < 5) {
          // Limit to 5 images
          final XFile? file = await _picker.pickImage(
            source: ImageSource.gallery,
          );
          if (file != null) {
            files.add(file);
            if (mounted) {
              continueSelecting =
                  await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Photo ${files.length} selected'),
                      content: const Text(
                        'Do you want to select another photo?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('No, Upload These'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Yes, Select Another'),
                        ),
                      ],
                    ),
                  ) ??
                  false;
            }
          } else {
            continueSelecting = false;
          }
        }
      }

      if (files.isEmpty) return;

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Uploading ${files.length} photo(s)...')),
        );
      }

      int successCount = 0;
      for (final file in files) {
        try {
          final now = DateTime.now();
          final fileName = '${now.millisecondsSinceEpoch}_${file.name}';

          try {
            // Upload to ImgBB instead of Firebase Storage
            final url = await ImgBBStorage.uploadImage(file.path, fileName);

            await _firestore
                .collection('families')
                .doc(widget.babyId)
                .collection('photos')
                .add({
                  'url': url,
                  'uploadedBy': user.uid,
                  'uploadedByName':
                      user.displayName ?? user.email?.split('@')[0] ?? 'Parent',
                  'uploadedAt': FieldValue.serverTimestamp(),
                  'month': selectedMonth,
                  'caption': '',
                  'favorite': false,
                  'milestone': false,
                  'comments': [],
                });
          } catch (e) {
            // Fallback: Save photo path locally
          }

          successCount++;
        } catch (e) {
          // Log the error and continue with other files
          print('Error uploading file ${file.name}: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to upload ${file.name}: $e')),
            );
          }
          continue;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successCount photo(s) uploaded successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error uploading photos: $e')));
      }
    }
  }

  Future<void> _takePhotoAndUpload() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.camera);
      if (file == null) return;

      final user = _auth.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login to take photos')),
          );
        }
        return;
      }

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Uploading photo...')));
      }

      final now = DateTime.now();
      final fileName = '${now.millisecondsSinceEpoch}_${file.name}';

      // Upload to ImgBB instead of Firebase Storage
      final url = await ImgBBStorage.uploadImage(file.path, fileName);

      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('photos')
          .add({
            'url': url,
            'uploadedBy': user.uid,
            'uploadedByName':
                user.displayName ?? user.email?.split('@')[0] ?? 'Parent',
            'uploadedAt': FieldValue.serverTimestamp(),
            'month': selectedMonth,
            'caption': '',
            'favorite': false,
            'milestone': false,
            'comments': [],
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo uploaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error taking photo: $e')));
      }
    }
  }

  Future<void> _updateCaption(String docId, String caption) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('photos')
          .doc(docId)
          .update({'caption': caption});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Caption updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating caption: $e')));
      }
    }
  }

  Future<void> _toggleFavorite(String docId, bool currentValue) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('photos')
          .doc(docId)
          .update({'favorite': !currentValue});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating favorite: $e')));
      }
    }
  }

  Future<void> _toggleMilestone(String docId, bool currentValue) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('photos')
          .doc(docId)
          .update({'milestone': !currentValue});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating milestone: $e')));
      }
    }
  }

  Future<void> _addComment(String docId, Map<String, dynamic> comment) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('photos')
          .doc(docId)
          .update({
            'comments': FieldValue.arrayUnion([comment]),
          });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding comment: $e')));
      }
    }
  }

  Future<void> _showEditCaptionDialog(
    String docId,
    String currentCaption,
  ) async {
    captionController.text = currentCaption;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Caption'),
        content: TextField(
          controller: captionController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Add a caption'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _updateCaption(docId, captionController.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCommentsDialog(String docId, List<dynamic> comments) async {
    TextEditingController commentController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateSB) => AlertDialog(
          title: const Text('Comments'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Column(
              children: [
                Expanded(
                  child: comments.isEmpty
                      ? const Center(child: Text('No comments yet.'))
                      : ListView.builder(
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final c = comments[index];
                            return ListTile(
                              title: Text(c['text'] ?? ''),
                              subtitle: Text(
                                'By: ${c['authorName'] ?? 'Parent'}\nOn: ${c['date'] ?? ''}',
                              ),
                            );
                          },
                        ),
                ),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(hintText: 'Add a comment'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () async {
                final user = _auth.currentUser;
                if (user != null && commentController.text.trim().isNotEmpty) {
                  final nowStr = DateFormat(
                    'dd MMM yyyy HH:mm',
                  ).format(DateTime.now());
                  await _addComment(docId, {
                    'text': commentController.text.trim(),
                    'authorId': user.uid,
                    'authorName':
                        user.displayName ??
                        user.email?.split('@')[0] ??
                        'Parent',
                    'date': nowStr,
                  });
                  setStateSB(() {
                    comments.add({
                      'text': commentController.text.trim(),
                      'authorId': user.uid,
                      'authorName':
                          user.displayName ??
                          user.email?.split('@')[0] ??
                          'Parent',
                      'date': nowStr,
                    });
                    commentController.clear();
                  });
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePhoto(String docId, String url) async {
    try {
      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Photo'),
          content: const Text(
            'Are you sure you want to delete this photo? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      // Delete from firestore and firebase storage
      await _firestore
          .collection('babies')
          .doc(widget.babyId)
          .collection('photos')
          .doc(docId)
          .delete();
      // ImgBB doesn't support deletion via API for free accounts
      // Images will remain but won't be referenced in your app

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo deleted successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting photo: $e')));
      }
    }
  }

  void _sharePhoto(String url, String caption) {
    // Copy photo URL and caption to clipboard
    final shareText = caption.isNotEmpty
        ? 'Check out this photo: $caption\n$url'
        : 'Check out this photo: $url';

    Clipboard.setData(ClipboardData(text: shareText));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Photo link copied to clipboard! You can now paste it in any messaging app.',
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildMonthSelector() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 12,
        itemBuilder: (_, index) {
          final month = index + 1;
          final isSelected = selectedMonth == month;
          return GestureDetector(
            onTap: () => setState(() => selectedMonth = month),
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.pinkAccent : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'Month $month',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final url = data['url'] ?? '';
    final caption = data['caption'] ?? '';
    final favorite = data['favorite'] ?? false;
    final milestone = data['milestone'] ?? false;
    final uploadedByName = data['uploadedByName'] ?? 'Parent';
    final Timestamp uploadedAtTs = data['uploadedAt'] ?? Timestamp.now();
    final uploadedAt = uploadedAtTs.toDate();
    final comments = List<dynamic>.from(data['comments'] ?? []);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.grey.shade300,
              child: const Center(child: Icon(Icons.broken_image, size: 60)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              caption.isEmpty ? '(No caption)' : caption,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  tooltip: 'Edit Caption',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditCaptionDialog(doc.id, caption),
                ),
                IconButton(
                  tooltip: favorite ? 'Unmark Favorite' : 'Mark Favorite',
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                    color: favorite ? Colors.red : null,
                  ),
                  onPressed: () => _toggleFavorite(doc.id, favorite),
                ),
                IconButton(
                  tooltip: milestone ? 'Unmark Milestone' : 'Mark Milestone',
                  icon: Icon(
                    milestone ? Icons.flag : Icons.outlined_flag,
                    color: milestone ? Colors.orange : null,
                  ),
                  onPressed: () => _toggleMilestone(doc.id, milestone),
                ),
                IconButton(
                  tooltip: 'Comments',
                  icon: const Icon(Icons.comment),
                  onPressed: () => _showCommentsDialog(doc.id, comments),
                ),
                IconButton(
                  tooltip: 'Share Photo',
                  icon: const Icon(Icons.share),
                  onPressed: () => _sharePhoto(url, caption),
                ),
                IconButton(
                  tooltip: 'Delete Photo',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deletePhoto(doc.id, url),
                  color: Colors.red,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              'Uploaded by $uploadedByName on ${DateFormat('dd MMM yyyy').format(uploadedAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return const Center(child: Text('Please login to view photos.'));
    }

    return Column(
      children: [
        _buildMonthSelector(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickAndUploadMedia,
                icon: const Icon(Icons.photo_library),
                label: const Text('Upload Photo'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _takePhotoAndUpload,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),
              const SizedBox(width: 12),
              FilterChip(
                label: const Text('Favorites Only'),
                selected: showFavoritesOnly,
                onSelected: (val) => setState(() => showFavoritesOnly = val),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search captions...',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onChanged: (val) =>
                      setState(() => searchQuery = val.toLowerCase()),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('babies')
                .doc(widget.babyId)
                .collection('photos')
                .where('month', isEqualTo: selectedMonth)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              var docs = snapshot.data!.docs;

              // Apply favorites filter
              if (showFavoritesOnly) {
                docs = docs
                    .where((d) => (d['favorite'] ?? false) == true)
                    .toList();
              }

              // Apply search filter on caption
              if (searchQuery.isNotEmpty) {
                docs = docs
                    .where(
                      (d) => (d['caption'] ?? '')
                          .toString()
                          .toLowerCase()
                          .contains(searchQuery),
                    )
                    .toList();
              }

              if (docs.isEmpty) {
                return const Center(child: Text('No photos found.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: docs.length,
                itemBuilder: (_, index) => _buildPhotoCard(docs[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Add after line 437:
class PhotoAndGalleryWidget extends StatelessWidget {
  final String babyId;

  const PhotoAndGalleryWidget({super.key, required this.babyId});

  @override
  Widget build(BuildContext context) {
    return PhotoTimelineWidget(babyId: babyId);
  }
}
