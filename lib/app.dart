import 'package:flutter/material.dart';
import 'screens/splash_page.dart';
import 'services/theme_service.dart';

class PassionDuDessinApp extends StatelessWidget {
  const PassionDuDessinApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color bleuPassion = Color(0xFF005A9C);
    const Color orangePassion = Color(0xFFFF6B00);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, mode, _) {
        debugPrint('THEME APPLIQUÉ : $mode');

        return MaterialApp(
          title: 'Passion du Dessin',
          debugShowCheckedModeBanner: false,

          // 🌙 Thème : écoute ThemeService.themeMode
          themeMode: mode,

          // ☀️ Thème clair
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: bleuPassion,
              brightness: Brightness.light,
              primary: bleuPassion,
              secondary: orangePassion,
            ),
            useMaterial3: true,
          ),

          // 🌙 Thème sombre
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: bleuPassion,
              brightness: Brightness.dark,
              primary: bleuPassion,
              secondary: orangePassion,
            ),
            useMaterial3: true,
          ),

          home: const SplashPage(),
        );
      },
    );
  }
}