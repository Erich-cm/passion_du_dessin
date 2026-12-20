import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/seed_service.dart';
import '../services/theme_service.dart';
import '../services/role_service.dart';
import 'auth/login_page.dart';
import 'validation_page.dart';
import 'my_submissions_page.dart';
import 'my_quiz_results_page.dart';
import 'my_certificates_page.dart';
import 'my_badge_page.dart';
import 'leaderboard_page.dart';
import 'community_page.dart';
import 'admin_panel_page.dart';
import 'admin_users_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;

    // Helper : teinte douce adaptée au thème (clair = xxx[50], sombre = opacity 0.15)
    Color tint(Color base, Color lightShade) =>
        isDark ? base.withOpacity(0.15) : lightShade;

    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        return ValueListenableBuilder<String>(
          valueListenable: RoleService.role,
          builder: (context, role, __) {
            final en = lang == 'en';
            final isTeacher = role == 'teacher' || role == 'admin';
            final isAdmin = role == 'admin';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005A9C).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person,
                        size: 80, color: Color(0xFF005A9C)),
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user?.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      String nom = user?.email?.split('@').first ??
                          (en ? 'User' : 'Utilisateur');
                      int xp = 0;
                      int badgesCount = 0;

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data =
                            snapshot.data!.data() as Map<String, dynamic>;
                        final stored = (data['nom'] as String?)?.trim();
                        if (stored != null && stored.isNotEmpty) nom = stored;
                        xp = (data['xp'] ?? 0) as int;
                        badgesCount = (data['badges'] as List?)?.length ?? 0;
                      }

                      return Column(
                        children: [
                          Text(
                            nom,
                            style: GoogleFonts.montserrat(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user?.email ??
                                (en ? 'Unknown email' : 'Email inconnu'),
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                avatar: const Icon(Icons.star,
                                    color: Color(0xFFFF6B00), size: 18),
                                label: Text('$xp XP'),
                                backgroundColor:
                                    tint(const Color(0xFFFF6B00),
                                        const Color(0xFFFFF3E0)),
                              ),
                              Chip(
                                avatar: const Icon(Icons.military_tech,
                                    color: Color(0xFF005A9C), size: 18),
                                label: Text('$badgesCount badges'),
                                backgroundColor: tint(const Color(0xFF005A9C),
                                    const Color(0xFFE3F2FD)),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      en ? 'My account' : 'Mon compte',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 1. Mes soumissions
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.assignment_turned_in,
                          color: Color(0xFF005A9C)),
                      title: Text(en ? 'My submissions' : 'Mes soumissions'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MySubmissionsPage()));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 2. Mes résultats QCM
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.quiz, color: Color(0xFF005A9C)),
                      title: Text(en ? 'My quiz results' : 'Mes résultats QCM'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MyQuizResultsPage()));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 3. Mes certificats
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.workspace_premium,
                          color: Color(0xFFFF6B00)),
                      title: Text(en ? 'My certificates' : 'Mes certificats'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MyCertificatesPage()));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 4. Mes badges & XP
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.military_tech,
                          color: Color(0xFF005A9C)),
                      title: Text(en ? 'My badges & XP' : 'Mes badges & XP'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MyBadgesPage()));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 5. Classement XP
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.leaderboard,
                          color: Color(0xFFFF6B00)),
                      title: Text(en ? 'XP Leaderboard' : 'Classement XP'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LeaderboardPage()));
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 6. Communauté
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.groups,
                          color: Color(0xFF005A9C)),
                      title: Text(en ? 'Community' : 'Communauté'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CommunityPage()));
                      },
                    ),
                  ),

                  // --- Cartes formateur ---
                  if (isTeacher) ...[
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: tint(Colors.green, Colors.green[50]!),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.edit_note,
                            color: Colors.green),
                        title: Text(
                          en
                              ? 'Course management'
                              : 'Gestion des cours (formateur)',
                        ),
                        subtitle: Text(
                          en
                              ? 'Add lessons, videos, PDFs, exercises'
                              : 'Ajouter des leçons, vidéos, PDF, exercices',
                        ),
                        trailing:
                            const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AdminPanelPage()));
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: tint(Colors.orange, Colors.orange[50]!),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.fact_check,
                            color: Colors.deepOrange),
                        title: Text(en
                            ? 'Exercise validation'
                            : 'Validation des exercices'),
                        subtitle:
                            Text(en ? 'Teacher area' : 'Espace formateur'),
                        trailing:
                            const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ValidationPage()));
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      color: tint(Colors.blue, Colors.blue[50]!),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.cloud_upload,
                            color: Colors.blueAccent),
                        title: Text(
                          en
                              ? 'Initialize lessons (Firestore)'
                              : 'Initialiser les leçons (Firestore)',
                        ),
                        subtitle: Text(
                          en
                              ? 'Create lessons for the 4 courses'
                              : 'Créer les leçons des 4 cours',
                        ),
                        trailing:
                            const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () async {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(en
                                    ? 'Initializing...'
                                    : 'Initialisation en cours...')),
                          );
                          try {
                            await SeedService.seedAllCourses();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(en
                                      ? 'Lessons initialized successfully!'
                                      : 'Leçons initialisées avec succès !'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '${en ? 'Error' : 'Erreur'} : $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                    // Carte admin
                    if (isAdmin) ...[
                      const SizedBox(height: 10),
                      Card(
                        elevation: 0,
                        color: tint(Colors.red, Colors.red[50]!),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const Icon(Icons.shield, color: Colors.red),
                          title: Text(en
                              ? 'User management'
                              : 'Gestion des utilisateurs'),
                          subtitle: Text(en
                              ? 'Promote students to teacher / admin'
                              : 'Promouvoir en formateur / admin'),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminUsersPage()));
                          },
                        ),
                      ),
                    ],
                  ],

                  // 7. Paramètres
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: const Icon(Icons.settings,
                          color: Color(0xFF005A9C)),
                      title: Text(en ? 'Settings' : 'Paramètres'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SettingsPage()));
                      },
                    ),
                  ),

                  // Déconnexion
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        RoleService.stopListening();
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginPage()),
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(en ? 'Sign out' : 'Se déconnecter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            tint(Colors.red, Colors.red[50]!),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}