import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../navigation/navigation_page.dart';
import 'auth/login_page.dart';
import '../services/theme_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // 1. Durée minimum d'affichage du logo (branding)
    final minDelay = Future<void>.delayed(const Duration(seconds: 2));

    // 2. On attend le PREMIER état d'authentification (restauration incluse)
    final firstAuthState = FirebaseAuth.instance.authStateChanges().first;

    final results = await Future.wait<dynamic>([minDelay, firstAuthState]);
    final User? user = results[1] as User?;

    if (!mounted) return;
    

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user != null ? const NavigationPage() : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.settings,
                  size: 140,
                  color: const Color(0xFF00467F),
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      offset: const Offset(4, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                Transform.translate(
                  offset: const Offset(12, 0),
                  child: Transform.rotate(
                    angle: -0.3,
                    child: const Icon(
                      Icons.architecture,
                      size: 65,
                      color: Color(0xFFFF6B00),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Passion du Dessin',
              style: GoogleFonts.montserrat(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: const Color(0xFF005A9C),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Le dessin au cœur de l\'industrie',
              style: TextStyle(color: Colors.grey, fontSize: 15, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 60),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Color(0xFFFF6B00),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
