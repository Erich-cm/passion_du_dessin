import 'package:flutter/material.dart';
import 'screens/auth/login_page.dart'; // On importe la page de Login

class PassionDuDessinApp extends StatelessWidget {
  const PassionDuDessinApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color bleuPassion = Color(0xFF005A9C);
    const Color orangePassion = Color(0xFFFF6B00);

    return MaterialApp(
      title: 'Passion du Dessin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: bleuPassion,
          primary: bleuPassion,
          secondary: orangePassion,
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(), // C'est ici qu'on met le Login !
    );
  }
}