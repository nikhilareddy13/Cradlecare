import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionService {
  static const List<Permission> _requiredPermissions = [
    Permission.sms,
    Permission.phone,
    Permission.camera,
    Permission.storage,
    Permission.photos,
    Permission.notification,
    Permission.location,
    Permission.locationWhenInUse,
    Permission.microphone,
    Permission.contacts,
    Permission.calendar,
  ];

  static const List<Permission> _criticalPermissions = [
    Permission.sms,
    Permission.phone,
    Permission.notification,
  ];

  /// Request all required permissions
  static Future<bool> requestAllPermissions() async {
    Map<Permission, PermissionStatus> statuses = await _requiredPermissions
        .request();

    // Check if all critical permissions are granted
    bool allCriticalGranted = true;
    for (Permission permission in _criticalPermissions) {
      if (statuses[permission] != PermissionStatus.granted) {
        allCriticalGranted = false;
        break;
      }
    }

    return allCriticalGranted;
  }

  /// Request specific permission
  static Future<bool> requestPermission(Permission permission) async {
    PermissionStatus status = await permission.request();
    return status == PermissionStatus.granted;
  }

  /// Check if permission is granted
  static Future<bool> isPermissionGranted(Permission permission) async {
    PermissionStatus status = await permission.status;
    return status == PermissionStatus.granted;
  }

  /// Check if all critical permissions are granted
  static Future<bool> areAllCriticalPermissionsGranted() async {
    for (Permission permission in _criticalPermissions) {
      if (!await isPermissionGranted(permission)) {
        return false;
      }
    }
    return true;
  }

  /// Show permission dialog
  static Future<bool> showPermissionDialog(BuildContext context) async {
    bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permissions Required'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This app needs the following permissions to work properly:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                PermissionItem(
                  icon: Icons.sms,
                  title: 'SMS',
                  description:
                      'To automatically read OTP codes for verification',
                ),
                PermissionItem(
                  icon: Icons.phone,
                  title: 'Phone',
                  description:
                      'For phone number verification and authentication',
                ),
                PermissionItem(
                  icon: Icons.camera_alt,
                  title: 'Camera',
                  description:
                      'To take photos for profile pictures and baby photos',
                ),
                PermissionItem(
                  icon: Icons.photo_library,
                  title: 'Photos',
                  description: 'To access and save photos from gallery',
                ),
                PermissionItem(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  description: 'To send reminders and important updates',
                ),
                PermissionItem(
                  icon: Icons.location_on,
                  title: 'Location',
                  description:
                      'For location-based features and emergency contacts',
                ),
                PermissionItem(
                  icon: Icons.mic,
                  title: 'Microphone',
                  description: 'To record voice notes and audio messages',
                ),
                PermissionItem(
                  icon: Icons.contacts,
                  title: 'Contacts',
                  description:
                      'To add emergency contacts and share with family',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Deny'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Grant Permissions'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      return await requestAllPermissions();
    }
    return false;
  }

  /// Show settings dialog when permissions are permanently denied
  static Future<void> showSettingsDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permissions Required'),
          content: const Text(
            'Some permissions are required for the app to function properly. '
            'Please enable them in the app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  /// Get permission status text
  static String getPermissionStatusText(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      case PermissionStatus.provisional:
        return 'Provisional';
    }
  }

  /// Check and request permissions with user-friendly flow
  static Future<bool> checkAndRequestPermissions(BuildContext context) async {
    // First check if critical permissions are already granted
    if (await areAllCriticalPermissionsGranted()) {
      return true;
    }

    // Show explanation dialog
    bool userAccepted = await showPermissionDialog(context);
    if (!userAccepted) {
      return false;
    }

    // Check if any permissions are permanently denied
    bool hasPermissionsPermanentlyDenied = false;
    for (Permission permission in _criticalPermissions) {
      PermissionStatus status = await permission.status;
      if (status == PermissionStatus.permanentlyDenied) {
        hasPermissionsPermanentlyDenied = true;
        break;
      }
    }

    if (hasPermissionsPermanentlyDenied) {
      await showSettingsDialog(context);
      return false;
    }

    return await areAllCriticalPermissionsGranted();
  }
}

class PermissionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const PermissionItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Colors.blue[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
