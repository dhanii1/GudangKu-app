import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Package session
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession(); // Fungsi cek session saat inisialisasi splash screen
  }

  // === Cek Session Login ===
  Future<void> _checkSession() async {
    // Splash screen 3 detik
    await Future.delayed(const Duration(seconds: 3));

    // Ambil data session
    final prefs = await SharedPreferences.getInstance();
    bool isLogin =
        prefs.getBool('isLogin') ?? false; // Default false jika belum ada

    if (!mounted) return;

    if (isLogin) {
      // Session TRUE, langsung ke Home Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      // Session FALSE, ke Login Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueAccent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.storefront, size: 100, color: Colors.white),
            SizedBox(height: 20),
            Text(
              "GudangKu",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
