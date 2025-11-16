// ==================== lib/screens/splash_screen.dart ====================
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'login_page.dart';
import 'siswa/siswa_dashboard.dart';
import 'guru/guru_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    try {
      final isLoggedIn = await _storage.isLoggedIn();

      if (isLoggedIn) {
        final user = await _storage.getUser();
        if (user != null && mounted) {
          // Auto login
          if (user.role == 'guru_bk') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => GuruDashboard(user: user),
              ),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SiswaDashboard(user: user),
              ),
            );
          }
          return;
        }
      }

      // Belum login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } catch (e) {
      print('Error checking login status: $e');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.psychology_rounded, size: 100, color: Colors.white),
              SizedBox(height: 20),
              Text(
                'Sistem Konseling BK',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'MBTI • RIASEC • Konseling',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
