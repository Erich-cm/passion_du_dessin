import 'package:flutter/material.dart';
import '../screens/home_page.dart';
import '../screens/courses_page.dart';
import '../screens/exercises_page.dart';
import '../screens/ai_page.dart';
import '../screens/profile_page.dart';
import '../services/theme_service.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    HomePage(),
    CoursesPage(),
    ExercisesPage(),
    AiPage(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    const blueColor = Color(0xFF005A9C);
    const orangeColor = Color(0xFFFF6B00);

    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';

        final titles = [
          en ? 'Home' : 'Accueil',
          en ? 'Courses' : 'Cours',
          en ? 'Exercises' : 'Exercices',
          en ? 'AI Assistant' : 'Assistant IA',
          en ? 'Profile' : 'Profil',
        ];
        final labels = [
          en ? 'Home' : 'Accueil',
          en ? 'Courses' : 'Cours',
          en ? 'Exercises' : 'Exercices',
          en ? 'AI' : 'IA',
          en ? 'Profile' : 'Profil',
        ];

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: false,
            backgroundColor: blueColor,
            foregroundColor: Colors.white,
            title: Text(
              titles[_selectedIndex],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
          bottomNavigationBar: NavigationBar(
            height: 72,
            selectedIndex: _selectedIndex,
            indicatorColor: orangeColor.withValues(alpha: 0.18),
            onDestinationSelected: _onItemTapped,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: labels[0],
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: labels[1],
              ),
              NavigationDestination(
                icon: const Icon(Icons.draw_outlined),
                selectedIcon: const Icon(Icons.draw),
                label: labels[2],
              ),
              NavigationDestination(
                icon: const Icon(Icons.smart_toy_outlined),
                selectedIcon: const Icon(Icons.smart_toy),
                label: labels[3],
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: labels[4],
              ),
            ],
          ),
        );
      },
    );
  }
}