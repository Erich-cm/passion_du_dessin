import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/theme_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';

        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'Settings' : 'Paramètres'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeService.themeMode,
            builder: (context, mode, _) {
              final isDark = mode == ThemeMode.dark;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    en ? 'Appearance' : 'Apparence',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: SwitchListTile(
                      title: Text(en ? 'Dark mode' : 'Mode sombre'),
                      subtitle: Text(en ? 'Use the dark theme' : 'Adapter l\'application au thème sombre'),
                      value: isDark,
                      activeColor: const Color(0xFFFF6B00),
                      onChanged: (v) async {
                        await ThemeService.setTheme(v);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    en ? 'Language' : 'Langue',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(en ? 'Application language' : 'Langue de l\'application'),
                      subtitle: Text(en ? 'English' : 'Français'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (_) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                title: const Text('Français'),
                                onTap: () {
                                  ThemeService.setLanguage('fr');
                                  Navigator.pop(context);
                                },
                              ),
                              ListTile(
                                title: const Text('English'),
                                onTap: () {
                                  ThemeService.setLanguage('en');
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    en ? 'About' : 'À propos',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 0,
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Passion du Dessin'),
                      subtitle: Text(
                        en ? 'Drawing at the heart of industry — v1.0' : 'Le dessin au cœur de l\'industrie — v1.0',
                      ),
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'Passion du Dessin',
                          applicationVersion: '1.0.0',
                          applicationLegalese: en
                              ? 'Training app for technical drawing and mechanical engineering.'
                              : 'Application de formation en dessin industriel et génie mécanique.',
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              en
                                  ? 'Courses: AutoCAD Mechanics, SolidWorks - CAD, Mechanical Design (CAD) and Blueprint Reading.'
                                  : 'Cours disponibles : AutoCAD Mécanique, SolidWorks - CAO, Conception Mécanique (CAO) et Lecture de Plans.',
                              style: GoogleFonts.montserrat(fontSize: 13),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}