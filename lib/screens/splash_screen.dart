import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startSplash();
  }

  void _startSplash() {
    Timer(const Duration(seconds: 3), () {
      // Mengarahkan ke LoginScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo / Icon HydroFarm
            Image.asset(
              'assets/logo.png',
              width: 140,
              height: 140,
              errorBuilder: (context, error, stackTrace) {
                // Tampilan cadangan jika gambar logo.png belum dimasukkan ke folder assets
                return const Icon(
                  Icons.eco_rounded,
                  size: 100,
                  color: Color(0xFF0D7C66),
                );
              },
            ),
            const SizedBox(height: 16),
            const Text(
              "HYDROFARM",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Color(0xFF0D7C66),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Tanam Lebih Mudah, Panen Lebih Pasti",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: Color(0xFF0D7C66),
            ),
          ],
        ),
      ),
    );
  }
}
