import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- Nouvel import
import 'package:google_fonts/google_fonts.dart';
import '../../navigation/navigation_page.dart';
import 'register_page.dart';
import '../../services/theme_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Fonction de connexion Firebase
  Future<void> _login() async {
    // 1. Afficher le chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 2. Tenter la connexion avec Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 3. Si ça marche, aller au menu
      if (mounted) {
        Navigator.pop(context); // Fermer le chargement
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NavigationPage()),
        );
      }
    } catch (e) {
      // 4. Si erreur, afficher le message
      if (mounted) {
        Navigator.pop(context); // Fermer le chargement
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : Identifiants incorrects ou compte inexistant.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- LOGO 3D : ENGRENAGE + COMPAS ---
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.settings,
                    size: 120,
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
                    offset: const Offset(10, 0),
                    child: Transform.rotate(
                      angle: -0.3,
                      child: const Icon(
                        Icons.architecture,
                        size: 55,
                        color: Color(0xFFFF6B00),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // --- TITRE ---
              Text(
                'Passion du Dessin',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: const Color(0xFF005A9C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Connectez-vous pour continuer',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 40),
              
              // Champ Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Champ Mot de passe
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // --- LE BOUTON SE CONNECTER ---
              ElevatedButton(
                onPressed: _login, // On appelle la fonction _login
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005A9C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Se connecter',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              
              // Bouton S'inscrire
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterPage(),
                    ),
                  );
                },
                child: Text(
                  'Pas encore de compte ? S\'inscrire',
                  style: GoogleFonts.montserrat(color: const Color(0xFF005A9C), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}