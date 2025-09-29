import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/family_service.dart';

class MotherProfilePage extends StatefulWidget {
  final bool isEditing;
  const MotherProfilePage({super.key, this.isEditing = false});

  @override
  State<MotherProfilePage> createState() => _MotherProfilePageState();
}

class _MotherProfilePageState extends State<MotherProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _motherNameController = TextEditingController();
  final TextEditingController _babyNameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  DateTime? _babyDob;
  String? _babyGender;

  bool _loading = false;
  String? _familyCode;

  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    if (widget.isEditing) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        _motherNameController.text = data['motherName'] ?? '';
        _babyNameController.text = data['babyName'] ?? '';
        _contactController.text = data['contact'] ?? '';
        if (data['babyDob'] != null) {
          _babyDob = (data['babyDob'] as Timestamp).toDate();
        }
        _babyGender = data['babyGender'];
        _familyCode = data['familyCode'];
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickBabyDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _babyDob ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _babyDob = picked;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_babyDob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select baby\'s date of birth')),
      );
      return;
    }

    if (_babyGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select baby\'s gender')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      String familyCode;

      if (_familyCode == null && !widget.isEditing) {
        // Create new family for first-time setup
        familyCode = await FamilyService.createFamily(
          babyName: _babyNameController.text.trim(),
          babyDob: _babyDob!,
          babyGender: _babyGender!,
          creatorName: _motherNameController.text.trim(),
          creatorRole: 'mother',
          creatorContact: _contactController.text.trim().isEmpty
              ? null
              : _contactController.text.trim(),
        );

        setState(() {
          _familyCode = familyCode;
        });
      } else if (_familyCode != null && widget.isEditing) {
        // Update existing family data
        await FamilyService.updateBabyInfo(
          familyCode: _familyCode!,
          babyName: _babyNameController.text.trim(),
          babyDob: _babyDob!,
          babyGender: _babyGender!,
        );
        familyCode = _familyCode!;
      } else {
        familyCode = _familyCode ?? '';
      }

      // Update user profile
      final profileData = {
        'motherName': _motherNameController.text.trim(),
        'babyName': _babyNameController.text.trim(),
        'contact': _contactController.text.trim(),
        'babyDob': _babyDob,
        'babyGender': _babyGender,
        'role': 'mother',
        'familyCode': familyCode,
        'profileSetupDone': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set(profileData, SetOptions(merge: true));

      if (!mounted) return;

      if (!widget.isEditing && familyCode.isNotEmpty) {
        // Show family code to user for first-time setup
        _showFamilyCodeDialog(familyCode);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Profile updated'
                  : 'Profile saved successfully',
            ),
          ),
        );

        if (widget.isEditing) {
          Navigator.of(context).pop(); // Return to dashboard after edit
        } else {
          Navigator.of(context).pushReplacementNamed(
            '/mother-dashboard',
          ); // After first setup, go to dashboard
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showFamilyCodeDialog(String familyCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Family Code Generated!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Share this code with your partner so they can connect to the same baby dashboard:',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.pink.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    familyCode,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: familyCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Family code copied to clipboard!'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Keep this code safe! Your partner will need it to access the shared baby dashboard.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacementNamed('/mother-dashboard');
            },
            child: const Text('Continue to Dashboard'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Mother Profile' : 'Mother Profile Setup',
        ),
        backgroundColor: Colors.pinkAccent,
        automaticallyImplyLeading: widget.isEditing,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _motherNameController,
                      decoration: const InputDecoration(
                        labelText: 'Mother\'s Name',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _babyNameController,
                      decoration: const InputDecoration(
                        labelText: 'Baby\'s Name',
                        prefixIcon: Icon(Icons.child_care),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter baby\'s name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _pickBabyDob,
                      child: AbsorbPointer(
                        child: TextFormField(
                          decoration: InputDecoration(
                            labelText: _babyDob == null
                                ? 'Select Baby\'s Date of Birth'
                                : 'Baby\'s DOB: ${_babyDob!.toLocal().toString().split(' ')[0]}',
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (val) => _babyDob == null
                              ? 'Please select baby\'s DOB'
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _babyGender,
                      decoration: const InputDecoration(
                        labelText: 'Baby\'s Gender',
                        prefixIcon: Icon(Icons.wc),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(
                          value: 'Female',
                          child: Text('Female'),
                        ),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _babyGender = val;
                        });
                      },
                      validator: (val) =>
                          val == null ? 'Please select baby\'s gender' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contactController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Contact Number (optional)',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_familyCode != null && widget.isEditing) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.pink.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.pink.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Family Code:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _familyCode!,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy),
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: _familyCode!),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Family code copied!'),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const Text(
                              'Share this code with your partner to connect to the same baby dashboard.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        widget.isEditing ? 'Update Profile' : 'Save & Continue',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
