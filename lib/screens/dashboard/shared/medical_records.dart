// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/imgbb_storage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:path_provider/path_provider.dart';

import 'package:pdf/widgets.dart' as pw;

class MockDocumentSnapshot {
  final String id;
  final Map<String, dynamic> _data;

  MockDocumentSnapshot(this.id, this._data);

  Map<String, dynamic>? data() => _data;
}

class MedicalRecordsWidget extends StatefulWidget {
  final String babyId;

  const MedicalRecordsWidget({super.key, required this.babyId});

  @override
  State<MedicalRecordsWidget> createState() => _MedicalRecordsWidgetState();
}

class _MedicalRecordsWidgetState extends State<MedicalRecordsWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  List<dynamic> _records =
      []; // Can hold both DocumentSnapshot and MockDocumentSnapshot
  List<dynamic> _filteredRecords = [];

  final _searchController = TextEditingController();
  DateTimeRange? _filterDateRange;

  bool _loading = true;

  // Form Controllers for add/edit
  final _doctorController = TextEditingController();
  final _reasonController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _visitDate;
  DateTime? _followUpDate;
  List<String> _uploadedImageUrls = [];

  bool _isEditing = false;
  String? _editingDocId;

  // Emergency health info (can be fetched/stored per user)
  String _emergencyInfo = '';

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _loadMedicalRecords();
    _fetchEmergencyInfo();
  }

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(initSettings);
  }

  Future<void> _loadMedicalRecords() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('medical_records')
          .orderBy('visitDate', descending: true)
          .get();

      setState(() {
        _records = snapshot.docs;
        _filteredRecords = snapshot.docs;
        _loading = false;
      });

      _applyFilters();
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading medical records: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fetchEmergencyInfo() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final doc = await _firestore
        .collection('families')
        .doc(widget.babyId)
        .get();
    setState(() {
      _emergencyInfo = doc.data()?['emergencyHealthInfo'] ?? '';
    });
  }

  void _applyFilters() {
    final search = _searchController.text.toLowerCase();
    _filteredRecords = _records.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final doctor = (data['doctor'] ?? '').toString().toLowerCase();
      final diagnosis = (data['diagnosis'] ?? '').toString().toLowerCase();
      final reason = (data['reason'] ?? '').toString().toLowerCase();

      bool matchesSearch =
          doctor.contains(search) ||
          diagnosis.contains(search) ||
          reason.contains(search);

      bool inDateRange = true;
      if (_filterDateRange != null) {
        final visitDate = (data['visitDate'] as Timestamp).toDate();
        inDateRange =
            visitDate.isAfter(
              _filterDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            visitDate.isBefore(
              _filterDateRange!.end.add(const Duration(days: 1)),
            );
      }

      return matchesSearch && inDateRange;
    }).toList();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2010),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _filterDateRange,
    );
    if (picked != null) {
      setState(() {
        _filterDateRange = picked;
        _applyFilters();
      });
    }
  }

  Future<void> _clearFilters() async {
    setState(() {
      _filterDateRange = null;
      _searchController.clear();
      _applyFilters();
    });
  }

  Future<void> _pickAndUploadImages() async {
    final ImagePicker picker = ImagePicker();

    // Show options to pick from gallery or camera
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Medical Record'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('From Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (file == null) return;

      final user = _auth.currentUser;
      if (user == null) return;

      // Validate file path
      final filePath = file.path;
      if (filePath.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid file path'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Check if file exists
      final imageFile = File(filePath);
      if (!await imageFile.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Selected file does not exist'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final fileName = file.name.isNotEmpty ? file.name : 'medical_image.jpg';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueFileName = '${timestamp}_$fileName';

      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                CircularProgressIndicator(strokeWidth: 2),
                SizedBox(width: 16),
                Text('Uploading image...'),
              ],
            ),
            duration: Duration(seconds: 3),
          ),
        );
      }

      // Upload to ImgBB with error handling
      final url = await ImgBBStorage.uploadImage(filePath, uniqueFileName);

      if (url.isNotEmpty && Uri.tryParse(url)?.hasAbsolutePath == true) {
        setState(() {
          _uploadedImageUrls.add(url);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Image uploaded successfully'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to upload image - invalid URL received'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _addOrUpdateRecord() async {
    if (_doctorController.text.trim().isEmpty || _visitDate == null) return;

    final user = _auth.currentUser;
    if (user == null) return;

    final data = {
      'doctor': _doctorController.text.trim(),
      'reason': _reasonController.text.trim(),
      'diagnosis': _diagnosisController.text.trim(),
      'medications': _medicationsController.text.trim(),
      'notes': _notesController.text.trim(),
      'visitDate': Timestamp.fromDate(_visitDate!),
      'followUpDate': _followUpDate != null
          ? Timestamp.fromDate(_followUpDate!)
          : null,
      'images': _uploadedImageUrls,
      'createdBy': user.displayName ?? user.email?.split('@')[0] ?? 'Parent',
      'createdByUid': user.uid,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (_isEditing && _editingDocId != null) {
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('medical_records')
            .doc(_editingDocId)
            .update(data);
      } else {
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('medical_records')
            .add(data);
      }

      // Reload records after successful save
      await _loadMedicalRecords();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Record updated successfully'
                  : 'Record added successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving record: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    _resetForm();

    Navigator.pop(context);
  }

  void _resetForm() {
    _doctorController.clear();
    _reasonController.clear();
    _diagnosisController.clear();
    _medicationsController.clear();
    _notesController.clear();
    _visitDate = null;
    _followUpDate = null;
    _uploadedImageUrls = [];
    _isEditing = false;
    _editingDocId = null;
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Medical Record Image'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Expanded(
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 64, color: Colors.red),
                          SizedBox(height: 16),
                          Text('Failed to load image'),
                        ],
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editRecord(dynamic doc) {
    final data = doc is DocumentSnapshot
        ? doc.data() as Map<String, dynamic>
        : (doc as MockDocumentSnapshot).data()!;
    final docId = doc is DocumentSnapshot
        ? doc.id
        : (doc as MockDocumentSnapshot).id;

    _doctorController.text = data['doctor'] ?? '';
    _reasonController.text = data['reason'] ?? '';
    _diagnosisController.text = data['diagnosis'] ?? '';
    _medicationsController.text = data['medications'] ?? '';
    _notesController.text = data['notes'] ?? '';
    _visitDate = (data['visitDate'] as Timestamp).toDate();
    _followUpDate = data['followUpDate'] != null
        ? (data['followUpDate'] as Timestamp).toDate()
        : null;
    _uploadedImageUrls =
        (data['images'] as List<dynamic>?)
            ?.cast<String>()
            .where((url) => url.isNotEmpty && Uri.tryParse(url) != null)
            .toList() ??
        [];
    _isEditing = true;
    _editingDocId = docId;
    _showAddEditDialog();
  }

  Future<void> _deleteRecord(String docId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('medical_records')
          .doc(docId)
          .delete();

      // Reload records after successful delete
      await _loadMedicalRecords();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Record deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting record: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showAddEditDialog() async {
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: Text(
            _isEditing ? 'Edit Medical Record' : 'Add Medical Record',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _doctorController,
                decoration: const InputDecoration(
                  labelText: 'Doctor / Hospital',
                ),
              ),
              TextField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  labelText: 'Reason / Symptoms',
                ),
              ),
              TextField(
                controller: _diagnosisController,
                decoration: const InputDecoration(labelText: 'Diagnosis'),
              ),
              TextField(
                controller: _medicationsController,
                decoration: const InputDecoration(
                  labelText: 'Medications Prescribed',
                ),
              ),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _visitDate == null
                          ? 'No Visit Date chosen'
                          : 'Visit Date: ${DateFormat('dd MMM yyyy').format(_visitDate!)}',
                      style: TextStyle(
                        color: _visitDate == null ? Colors.grey : Colors.black,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _visitDate ?? DateTime.now(),
                        firstDate: DateTime(2010),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => _visitDate = picked);
                        setDialogState(() => _visitDate = picked);
                      }
                    },
                    child: const Text('Pick Visit Date'),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _followUpDate == null
                          ? 'No Follow-Up Date'
                          : 'Follow-Up: ${DateFormat('dd MMM yyyy').format(_followUpDate!)}',
                      style: TextStyle(
                        color: _followUpDate == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _followUpDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => _followUpDate = picked);
                        setDialogState(() => _followUpDate = picked);
                      }
                    },
                    child: const Text('Pick Follow-Up Date'),
                  ),
                  if (_followUpDate != null)
                    IconButton(
                      onPressed: () {
                        setState(() => _followUpDate = null);
                        setDialogState(() => _followUpDate = null);
                      },
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear Follow-Up Date',
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_uploadedImageUrls.isNotEmpty) ...[
                const Text(
                  'Uploaded Images:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ..._uploadedImageUrls.map((url) {
                    // Validate URL before displaying
                    if (url.isEmpty ||
                        Uri.tryParse(url)?.hasAbsolutePath != true) {
                      return Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              color: Colors.red,
                              size: 20,
                            ),
                            Text('Invalid', style: TextStyle(fontSize: 10)),
                          ],
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            url,
                            height: 80,
                            width: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    Text(
                                      'Error',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _uploadedImageUrls.remove(url);
                              });
                              setDialogState(() {
                                _uploadedImageUrls.remove(url);
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Images'),
                onPressed: () async {
                  await _pickAndUploadImages();
                  setDialogState(() {});
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _resetForm();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _addOrUpdateRecord,
              child: Text(_isEditing ? 'Update' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordCard(dynamic doc) {
    final data = doc is DocumentSnapshot
        ? doc.data() as Map<String, dynamic>
        : (doc as MockDocumentSnapshot).data()!;
    final docId = doc is DocumentSnapshot
        ? doc.id
        : (doc as MockDocumentSnapshot).id;

    final visitDate = (data['visitDate'] as Timestamp).toDate();
    final followUpDate = data['followUpDate'] != null
        ? (data['followUpDate'] as Timestamp).toDate()
        : null;

    // Color coding by diagnosis keywords
    Color cardColor = Colors.white;
    final diagnosis = (data['diagnosis'] ?? '').toString().toLowerCase();
    if (diagnosis.contains('fever')) {
      cardColor = Colors.orange.shade100;
    } else if (diagnosis.contains('allergy')) {
      cardColor = Colors.blue.shade100;
    } else if (diagnosis.contains('cold') || diagnosis.contains('flu')) {
      cardColor = Colors.lightGreen.shade100;
    }

    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ExpansionTile(
        title: Text(
          '${data['doctor'] ?? 'Doctor/Hospital'} - ${DateFormat('dd MMM yyyy').format(visitDate)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${data['diagnosis'] ?? ''}'),
        childrenPadding: const EdgeInsets.all(12),
        children: [
          if (data['reason'] != null && (data['reason'] as String).isNotEmpty)
            Text('Reason: ${data['reason']}'),
          if (data['medications'] != null &&
              (data['medications'] as String).isNotEmpty)
            Text('Medications: ${data['medications']}'),
          if (data['notes'] != null && (data['notes'] as String).isNotEmpty)
            Text('Notes: ${data['notes']}'),
          if (followUpDate != null)
            Text(
              'Follow-Up: ${DateFormat('dd MMM yyyy').format(followUpDate)}',
            ),
          const SizedBox(height: 10),
          if ((data['images'] ?? []).isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: (data['images'] as List<dynamic>).map((img) {
                  final imageUrl = img.toString();
                  // Validate URL before attempting to load
                  if (imageUrl.isEmpty ||
                      Uri.tryParse(imageUrl)?.hasAbsolutePath != true) {
                    return Container(
                      width: 90,
                      height: 90,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      color: Colors.grey[300],
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image, color: Colors.grey),
                          Text('Invalid URL', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => _showImageDialog(imageUrl),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 90,
                              height: 90,
                              color: Colors.grey[300],
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  Text(
                                    'Load Error',
                                    style: TextStyle(fontSize: 8),
                                  ),
                                ],
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 90,
                              height: 90,
                              color: Colors.grey[200],
                              child: Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _editRecord(doc),
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: const Text(
                        'Are you sure you want to delete this record?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await _deleteRecord(docId);
                  }
                },
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportToPDF() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final query = await _firestore
        .collection('families')
        .doc(widget.babyId)
        .collection('medical_records')
        .orderBy('visitDate')
        .get();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: pw.Font.courier(),
          bold: pw.Font.courierBold(),
        ),
        build: (context) {
          return query.docs.map((doc) {
            final data = doc.data();
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  data['doctor'] ?? '',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                pw.Text(
                  'Visit Date: ${DateFormat('dd MMM yyyy').format((data['visitDate'] as Timestamp).toDate())}',
                ),
                pw.Text('Diagnosis: ${data['diagnosis'] ?? ''}'),
                pw.Text('Reason: ${data['reason'] ?? ''}'),
                pw.Text('Medications: ${data['medications'] ?? ''}'),
                pw.Text('Notes: ${data['notes'] ?? ''}'),
                if (data['followUpDate'] != null)
                  pw.Text(
                    'Follow-Up: ${DateFormat('dd MMM yyyy').format((data['followUpDate'] as Timestamp).toDate())}',
                  ),
                pw.SizedBox(height: 15),
              ],
            );
          }).toList();
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/medical_records.pdf');
    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Medical records exported to ${file.path}')),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _doctorController.dispose();
    _reasonController.dispose();
    _diagnosisController.dispose();
    _medicationsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        actions: [
          IconButton(
            tooltip: 'Filter by Date',
            icon: const Icon(Icons.filter_alt),
            onPressed: _pickDateRange,
          ),
          IconButton(
            tooltip: 'Clear Filters',
            icon: const Icon(Icons.clear),
            onPressed: _clearFilters,
          ),
          IconButton(
            tooltip: 'Export as PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exportToPDF,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by doctor, diagnosis or reason',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (_) {
                setState(() {
                  _applyFilters();
                });
              },
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filteredRecords.isEmpty
          ? Center(
              child: Text(
                'No medical records found.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: _filteredRecords.length,
              itemBuilder: (context, index) =>
                  _buildRecordCard(_filteredRecords[index]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _resetForm();
          _showAddEditDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
      bottomNavigationBar: _emergencyInfo.isEmpty
          ? null
          : Container(
              color: Colors.red.shade100,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Emergency Info: $_emergencyInfo',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Optional: Open dialog to edit emergency info
                    },
                    icon: const Icon(Icons.edit, color: Colors.red),
                  ),
                ],
              ),
            ),
    );
  }
}
