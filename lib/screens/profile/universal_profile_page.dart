import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/family_service.dart';
import '../../utils/debug_helper.dart';

class UniversalProfilePage extends StatefulWidget {
  final bool isEditing;
  const UniversalProfilePage({super.key, this.isEditing = false});

  @override
  State<UniversalProfilePage> createState() => _UniversalProfilePageState();
}

class _UniversalProfilePageState extends State<UniversalProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _babyNameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _familyCodeController = TextEditingController();

  DateTime? _babyDob;
  String? _babyGender;
  String? _selectedRole;

  bool _loading = false;
  String? _familyCode;
  bool _isCreatingNewFamily = true;
  Map<String, dynamic>? _familyData;
  bool _hasExistingFamily = false;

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
        _nameController.text = data['name'] ?? '';
        _babyNameController.text = data['babyName'] ?? '';
        _contactController.text = data['contact'] ?? '';
        _selectedRole = data['role'];

        if (data['babyDob'] != null) {
          _babyDob = (data['babyDob'] as Timestamp).toDate();
        }
        _babyGender = data['babyGender'];

        final familyCode = data['familyCode'];
        if (familyCode != null) {
          _familyCode = familyCode;
          _familyCodeController.text = familyCode;
          _hasExistingFamily = true;
          _isCreatingNewFamily = false;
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
          _babyNameController.text = familyData['babyName'] ?? '';
          _babyDob = familyData['babyDob'] != null
              ? (familyData['babyDob'] as Timestamp).toDate()
              : null;
          _babyGender = familyData['babyGender'];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Family found! Baby: ${familyData['babyName']}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid family code. Please check and try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error verifying family code: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _loading = false);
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
    DebugHelper.log('Starting profile save...');
    if (!_formKey.currentState!.validate()) {
      DebugHelper.error('Form validation failed', 'Form is not valid');
      return;
    }

    if (_selectedRole == null) {
      DebugHelper.error('Role not selected', 'User must select a role');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select your role')));
      return;
    }

    DebugHelper.log(
      'Selected role: $_selectedRole, Creating new family: $_isCreatingNewFamily',
    );

    if (_isCreatingNewFamily) {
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
    } else {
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
    }

    setState(() => _loading = true);

    try {
      String familyCode;

      if (_isCreatingNewFamily && !_hasExistingFamily) {
        // Create new family
        DebugHelper.log('Creating new family...');
        try {
          familyCode = await FamilyService.createFamily(
            babyName: _babyNameController.text.trim(),
            babyDob: _babyDob!,
            babyGender: _babyGender!,
            creatorName: _nameController.text.trim(),
            creatorRole: _selectedRole!,
            creatorContact: _contactController.text.trim().isEmpty
                ? null
                : _contactController.text.trim(),
          );
          DebugHelper.success('Family created with code: $familyCode');
        } catch (e) {
          DebugHelper.error('Failed to create family', e);
          rethrow;
        }
        setState(() {
          _familyCode = familyCode;
        });
      } else if (!_isCreatingNewFamily && !_hasExistingFamily) {
        // Join existing family
        final joinSuccess = await FamilyService.joinFamily(
          familyCode: _familyCodeController.text.trim(),
          memberName: _nameController.text.trim(),
          memberRole: _selectedRole!,
          memberContact: _contactController.text.trim().isEmpty
              ? null
              : _contactController.text.trim(),
        );

        if (!joinSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid family code. Please check and try again.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        familyCode = _familyCodeController.text.trim();
      } else {
        // Editing existing profile
        if (_familyCode != null && _isCreatingNewFamily) {
          await FamilyService.updateBabyInfo(
            familyCode: _familyCode!,
            babyName: _babyNameController.text.trim(),
            babyDob: _babyDob!,
            babyGender: _babyGender!,
          );
        }
        familyCode = _familyCode ?? '';
      }

      // Update user profile
      DebugHelper.log('Updating user profile...');
      final profileData = {
        'name': _nameController.text.trim(),
        'contact': _contactController.text.trim(),
        'role': _selectedRole,
        'familyCode': familyCode,
        'profileSetupDone': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Add baby info if creating new family or editing
      if (_isCreatingNewFamily || _hasExistingFamily) {
        profileData.addAll({
          'babyName': _babyNameController.text.trim(),
          'babyDob': _babyDob,
          'babyGender': _babyGender,
        });
      }

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .set(profileData, SetOptions(merge: true));
        DebugHelper.success('User profile updated successfully');
      } catch (e) {
        DebugHelper.error('Failed to update user profile', e);
        rethrow;
      }

      if (!mounted) return;

      if (!widget.isEditing && _isCreatingNewFamily && familyCode.isNotEmpty) {
        // Show family code to user for first-time setup
        _showFamilyCodeDialog(familyCode);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Profile updated'
                  : _isCreatingNewFamily
                  ? 'Family created successfully!'
                  : 'Successfully joined family!',
            ),
            backgroundColor: Colors.green,
          ),
        );

        if (widget.isEditing) {
          Navigator.of(context).pop();
        } else {
          // Navigate to appropriate dashboard based on role
          String dashboardRoute = '/mother-dashboard'; // default for most roles
          if (_selectedRole == 'father') {
            dashboardRoute = '/father-dashboard';
          }
          // For other roles (caregiver, grandparent, etc.), use mother dashboard
          // You can create specific dashboards for these roles later
          Navigator.of(context).pushReplacementNamed(dashboardRoute);
        }
      }
    } catch (e) {
      DebugHelper.error('Error saving profile', e);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
              'Share this code with your family members so they can connect to the same baby dashboard:',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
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
              'Keep this code safe! Family members will need it to access the shared baby dashboard.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              String dashboardRoute =
                  '/mother-dashboard'; // default for most roles
              if (_selectedRole == 'father') {
                dashboardRoute = '/father-dashboard';
              }
              // For other roles (caregiver, grandparent, etc.), use mother dashboard
              Navigator.of(context).pushReplacementNamed(dashboardRoute);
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
        title: Text(widget.isEditing ? 'Edit Profile' : 'Profile Setup'),
        backgroundColor: Colors.purple.shade400,
        automaticallyImplyLeading: widget.isEditing,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Role Selection
                    const Text(
                      'Select Your Role',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Your Role',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'mother',
                          child: Text('Mother'),
                        ),
                        DropdownMenuItem(
                          value: 'father',
                          child: Text('Father'),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedRole = val;
                        });
                      },
                      validator: (val) =>
                          val == null ? 'Please select your role' : null,
                    ),
                    const SizedBox(height: 24),

                    // Name Field
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Your Name',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Contact Field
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

                    if (!widget.isEditing && !_hasExistingFamily) ...[
                      // Family Setup Options
                      const Text(
                        'Family Setup',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: const Text(
                          'Choose "Create New Family" if you\'re the first person setting up your family profile. This will generate a unique family code that others can use to join. Choose "Join Existing Family" if someone in your family has already created a profile and shared the family code with you.',
                          style: TextStyle(fontSize: 14, color: Colors.blue),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('Create New Family'),
                              value: true,
                              groupValue: _isCreatingNewFamily,
                              onChanged: (val) {
                                setState(() {
                                  _isCreatingNewFamily = val!;
                                  _familyData = null;
                                  _familyCodeController.clear();
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('Join Existing Family'),
                              value: false,
                              groupValue: _isCreatingNewFamily,
                              onChanged: (val) {
                                setState(() {
                                  _isCreatingNewFamily = val!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (_isCreatingNewFamily || _hasExistingFamily) ...[
                      // Baby Information Section
                      const Text(
                        'Baby Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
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
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
                          ),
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
                    ],

                    if (!_isCreatingNewFamily && !_hasExistingFamily) ...[
                      // Family Code Section
                      const Text(
                        'Join Family',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _familyCodeController,
                              decoration: const InputDecoration(
                                labelText: 'Family Code',
                                prefixIcon: Icon(Icons.family_restroom),
                                border: OutlineInputBorder(),
                                hintText: 'Enter 6-digit family code',
                              ),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty
                                  ? 'Enter family code'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _verifyFamilyCode,
                            child: const Text('Verify'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_familyData != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.shade200),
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
                              Text(
                                'Baby Gender: ${_familyData!['babyGender']}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],

                    if (_familyCode != null && widget.isEditing) ...[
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
                                        content: Text(
                                          'Family code copied to clipboard!',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade400,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        widget.isEditing
                            ? 'Update Profile'
                            : _isCreatingNewFamily
                            ? 'Create Family & Continue'
                            : 'Join Family & Continue',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _babyNameController.dispose();
    _contactController.dispose();
    _familyCodeController.dispose();
    super.dispose();
  }
}
