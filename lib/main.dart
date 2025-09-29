import 'package:flutter/material.dart';
import 'utils/firebase_config.dart';
import 'notifications_service.dart';
import 'auth_wrapper.dart';
import 'services/user_preferences_service.dart';
import 'screens/debug/firebase_test_page.dart';
import 'screens/debug/firebase_permission_debug.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/register_page.dart';
import 'screens/auth/simple_register_page.dart';
import 'screens/auth/email_login_page.dart';
import 'screens/auth/email_register_page.dart';
import 'screens/auth/otp_verification_page.dart';
import 'screens/auth/forgot_password_page.dart';

import 'screens/profile/role_selection_page.dart';
import 'screens/profile/father_profile_page.dart';
import 'screens/profile/mother_profile_page.dart';
import 'screens/profile/universal_profile_page.dart';
import 'screens/dashboard/father_dashboard.dart';
import 'screens/dashboard/mother_dashboard.dart';
import 'screens/dashboard/baby_dashboard.dart';
import 'screens/setup/firebase_setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await FirebaseConfig.initialize();
    await NotificationService.init();
    await UserPreferencesService.init();
    runApp(const MainApp());
  } catch (e) {
    // Handle initialization errors
    print('Failed to initialize Firebase: $e');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Firebase Initialization Failed'),
                const SizedBox(height: 8),
                Text(e.toString()),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Restart the app
                    main();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CradleCare',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      routes: {
        '/setup': (context) => const FirebaseSetupScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/simple-register': (context) => const SimpleRegisterPage(),
        '/email-login': (context) => const EmailLoginPage(),
        '/email-register': (context) => const EmailRegisterPage(),
        '/otp': (context) => const OTPVerificationPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),

        '/role-selection': (context) => const RoleSelectionPage(),
        '/father-profile': (context) => const FatherProfilePage(),
        '/mother-profile': (context) => const MotherProfilePage(),
        '/universal-profile': (context) => const UniversalProfilePage(),
        '/father-dashboard': (context) => const FatherDashboard(),
        '/mother-dashboard': (context) => const MotherDashboard(),
        '/baby-dashboard': (context) => const BabyDashboard(
          babyId: 'default',
        ), // This route is kept for backward compatibility
        '/firebase-test': (context) => const FirebaseTestPage(),
        '/firebase-permission-debug': (context) =>
            const FirebasePermissionDebugScreen(),
      },
    );
  }
}
