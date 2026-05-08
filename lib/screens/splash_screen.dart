import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

/// The initial route of the application.
///
/// Responsible for determining the user's authentication state
/// and routing them to either the Dashboard (if logged in) or Login (if not).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _resolveSession();
  }

  /// Checks for an active session and routes accordingly.
  Future<void> _resolveSession() async {
    // Artificial delay to prevent a jarring flash of the splash screen.
    // In production, this allows time for async initialization (if any).
    await Future.delayed(const Duration(seconds: 1)); 

    // AuthService encapsulates the session check.
    final session = AuthService().currentSession;

    if (!mounted) return;

    if (session != null) {
       // User is authenticated -> Dashboard
       Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen())
      );
    } else {
      // User is Guest -> Login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
