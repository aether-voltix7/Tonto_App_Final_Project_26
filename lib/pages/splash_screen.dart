import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_landing_page.dart';
import '../main.dart';
import 'admin/admin_shell_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    // Small delay for splash visibility
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // 1. If a normal Supabase session exists, use it
    if (user != null) {
      const adminEmail = 'admin@tonto.com';
      if (user.email == adminEmail) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminShellPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
      return;
    }

    // 2. No Supabase session – check if admin was previously logged in via shared_preferences
    final prefs = await SharedPreferences.getInstance();
    final isAdminLoggedIn = prefs.getBool('isAdminLoggedIn') ?? false;

    if (isAdminLoggedIn) {
      // Restore admin session (no real user, just UI)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminShellPage()),
      );
    } else {
      // Not logged in at all – go to landing page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthLandingPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: Center(
        child: Image.asset(
          'assets/images/tonto_splash_screen.png',
          height: 120,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Text(
            'TONTO®',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Color(0xFF383E46),
            ),
          ),
        ),
      ),
    );
  }
}