import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/family_service.dart';

class FatherProfilePage extends StatefulWidget {
  final bool isEditing;
  const FatherProfilePage({super.key, this.isEditing = false});

  @override
  State<FatherProfilePage> createState() => _FatherProfilePageState();
}

class _FatherProfilePageState extends State<FatherProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _familyCodeController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  bool _loading = false;
  bool _hasExistingFamily = false;
  Map<String, dynamic>? _familyData;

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
        _fatherNameController.text = data['fatherName'] ?? '';
        _contactController.text = data['contact'] ?? '';

        final familyCode = data['familyCode'];
        if (familyCode != null) {
          _familyCodeController.text = familyCode;
          _hasExistingFamily = true;
          _familyData = await FamilyService.getFamilyData(familyCode);
        }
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

  Future<void> _verifyFamilyCode() async {
    final familyCode = _familyCodeController.text.trim();
    if (familyCode.isEmpty) return;

    setState(() => _loading = true);
    try {
      final familyData = await FamilyService.getFamilyData(familyCode);
      if (familyData != null) {
        setState(() {
          _familyData = familyData;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Family found! Baby: ${familyData['babyName']}'),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid family code. Please check and try again.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error verifying family code: $e')),
        );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final familyCode = _familyCodeController.text.trim();
    if (familyCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a family code')),
      );
      return;
    }

    if (_familyData == null && !_hasExistingFamily) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please verify the family code first')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      bool joinSuccess;

      if (!_hasExistingFamily) {
        // Join new family
        joinSuccess = await FamilyService.joinFamily(
          familyCode: familyCode,
          memberName: _fatherNameController.text.trim(),
          memberRole: 'father',
          memberContact: _contactController.text.trim().isEmpty
              ? null
              : _contactController.text.trim(),
        );

        if (!joinSuccess) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Invalid family code. Please check and try again.',
                ),
              ),
            );
          }
          return;
        }
      }

      // Update user profile
      final profileData = {
        'fatherName': _fatherNameController.text.trim(),
        'contact': _contactController.text.trim(),
        'role': 'father',
        'familyCode': familyCode,
        'profileSetupDone': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set(profileData, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Profile updated'
                : 'Successfully joined family!',
          ),
        ),
      );

      if (widget.isEditing) {
        Navigator.of(context).pop(); // Return to dashboard after edit
      } else {
        Navigator.of(context).pushReplacementNamed(
          '/father-dashboard',
        ); // After first setup, go to dashboard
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Father Profile' : 'Father Profile Setup',
        ),
        backgroundColor: Colors.blueAccent,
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
                      controller: _fatherNameController,
                      decoration: const InputDecoration(
                        labelText: 'Father\'s Name',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _familyCodeController,
                            decoration: const InputDecoration(
                              labelText: 'Family Code',
                              prefixIcon: Icon(Icons.family_restroom),
                              border: OutlineInputBorder(),
                              hintText: 'Enter 6-digit code from mother',
                            ),
                            validator: (val) =>
                                val == null || val.trim().isEmpty
                                ? 'Enter family code'
                                : null,
                            enabled: !_hasExistingFamily,
                          ),
                        ),
                        if (!_hasExistingFamily) ...[
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _verifyFamilyCode,
                            child: const Text('Verify'),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_familyData != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Family Information:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text('Baby Name: ${_familyData!['babyName']}'),
                            Text(
                              'Baby DOB: ${(_familyData!['babyDob'] as Timestamp).toDate().toString().split(' ')[0]}',
                            ),
                            Text('Baby Gender: ${_familyData!['babyGender']}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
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
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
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
