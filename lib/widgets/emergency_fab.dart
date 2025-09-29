import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/emergency_contact_service.dart';
import '../screens/dashboard/shared/emergency_contacts.dart';

class EmergencyFAB extends StatefulWidget {
  const EmergencyFAB({super.key});

  @override
  State<EmergencyFAB> createState() => _EmergencyFABState();
}

class _EmergencyFABState extends State<EmergencyFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Future<void> _callPrimaryContact() async {
    try {
      final primaryContact = await EmergencyContactService.getPrimaryContact();
      if (primaryContact != null) {
        final Uri launchUri = Uri(
          scheme: 'tel',
          path: primaryContact.phoneNumber,
        );
        if (await canLaunchUrl(launchUri)) {
          await launchUrl(launchUri);
        } else {
          _showError('Could not launch phone dialer');
        }
      } else {
        _showNoContactsDialog();
      }
    } catch (e) {
      _showError('Error calling primary contact: $e');
    }
  }

  Future<void> _sendEmergencySMS() async {
    try {
      final primaryContact = await EmergencyContactService.getPrimaryContact();
      if (primaryContact != null) {
        final Uri launchUri = Uri(
          scheme: 'sms',
          path: primaryContact.phoneNumber,
          queryParameters: {
            'body':
                'EMERGENCY! I need immediate help with the baby. Please call me back urgently.',
          },
        );
        if (await canLaunchUrl(launchUri)) {
          await launchUrl(launchUri);
        } else {
          _showError('Could not launch SMS');
        }
      } else {
        _showNoContactsDialog();
      }
    } catch (e) {
      _showError('Error sending emergency SMS: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void _showNoContactsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Emergency Contacts'),
        content: const Text(
          'You haven\'t set up any emergency contacts yet. Would you like to add some now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EmergencyContactsPage(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Contacts'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.emergency, color: Colors.red[600], size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Emergency Options',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildEmergencyOption(
                icon: Icons.call,
                title: 'Call Primary Contact',
                subtitle: 'Instantly call your primary emergency contact',
                color: Colors.green,
                onTap: () {
                  Navigator.pop(context);
                  _callPrimaryContact();
                },
              ),
              const SizedBox(height: 12),
              _buildEmergencyOption(
                icon: Icons.sms,
                title: 'Send Emergency SMS',
                subtitle: 'Send pre-written emergency message',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(context);
                  _sendEmergencySMS();
                },
              ),
              const SizedBox(height: 12),
              _buildEmergencyOption(
                icon: Icons.contacts,
                title: 'Manage Contacts',
                subtitle: 'Add or edit emergency contacts',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EmergencyContactsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildEmergencyOption(
                icon: Icons.local_hospital,
                title: 'Emergency Services',
                subtitle: 'Call local emergency number',
                color: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  _callEmergencyServices();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Future<void> _callEmergencyServices() async {
    // You can customize this based on your country's emergency number
    const emergencyNumber = '102'; // Changed to 102

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Emergency Services'),
        content: Text('This will call $emergencyNumber. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final Uri launchUri = Uri(scheme: 'tel', path: emergencyNumber);
              if (await canLaunchUrl(launchUri)) {
                await launchUrl(launchUri);
              } else {
                _showError('Could not launch phone dialer');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // Quick action buttons
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform.scale(
              scale: _animation.value,
              child: Opacity(
                opacity: _animation.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Call button
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: FloatingActionButton(
                        heroTag: "emergency_call",
                        onPressed: _callPrimaryContact,
                        backgroundColor: Colors.green,
                        child: const Icon(Icons.call, color: Colors.white),
                      ),
                    ),
                    // SMS button
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: FloatingActionButton(
                        heroTag: "emergency_sms",
                        onPressed: _sendEmergencySMS,
                        backgroundColor: Colors.blue,
                        child: const Icon(Icons.sms, color: Colors.white),
                      ),
                    ),
                    // Manage contacts button
                    Container(
                      margin: const EdgeInsets.only(bottom: 80),
                      child: FloatingActionButton(
                        heroTag: "emergency_contacts",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const EmergencyContactsPage(),
                            ),
                          );
                        },
                        backgroundColor: Colors.orange,
                        child: const Icon(Icons.contacts, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        // Main emergency button
        FloatingActionButton(
          heroTag: "emergency_main",
          onPressed: _isExpanded ? _toggleExpanded : _showEmergencyOptions,
          backgroundColor: Colors.red[600],
          child: AnimatedRotation(
            turns: _isExpanded ? 0.125 : 0,
            duration: const Duration(milliseconds: 300),
            child: const Icon(Icons.emergency, color: Colors.white, size: 28),
          ),
        ),
      ],
    );
  }
}
