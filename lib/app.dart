import 'package:flutter/material.dart';
import 'navigation/navigation_page.dart';

class PassionDuDessinApp extends StatelessWidget {
  const PassionDuDessinApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Les couleurs de Passion du Dessin
    const Color bleuPassion = Color(0xFF005A9C);
    const Color orangePassion = Color(0xFFFF6B00);

    return MaterialApp(
      title: 'Passion du Dessin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // On définit le bleu comme couleur principale
        colorScheme: ColorScheme.fromSeed(
          seedColor: bleuPassion,
          primary: bleuPassion,
          secondary: orangePassion,
        ),
        useMaterial3: true,
      ),
      home: const NavigationPage(),
    );
  }
}