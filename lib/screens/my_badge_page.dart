import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/xp_service.dart';
import '../services/theme_service.dart';

class MyBadgesPage extends StatelessWidget {
  const MyBadgesPage({super.key});

  static const Map<String, Map<String, String>> _i18n = {
    'welcome': {
      'fr': 'Bienvenue',
      'en': 'Welcome',
      'frDesc': 'Compte créé sur Passion du Dessin',
      'enDesc': 'Account created on Passion du Dessin',
    },
    'first_submission': {
      'fr': 'Premier Rendu',
      'en': 'First Submission',
      'frDesc': '1ère soumission d\'exercice',
      'enDesc': '1st exercise submission',
    },
    'qcm_3': {
      'fr': 'As du QCM',
      'en': 'Quiz Ace',
      'frDesc': '3 QCM réussis',
      'enDesc': '3 quizzes passed',
    },
    'qcm_5': {
      'fr': 'Maître du Quiz',
      'en': 'Quiz Master',
      'frDesc': '5 QCM réussis',
      'enDesc': '5 quizzes passed',
    },
    'certified': {
      'fr': 'Certifié',
      'en': 'Certified',
      'frDesc': '1 certificat obtenu',
      'enDesc': '1 certificate earned',
    },
    'xp_100': {
      'fr': 'Étoile Montante',
      'en': 'Rising Star',
      'frDesc': '100 XP cumulés',
      'enDesc': '100 XP earned',
    },
    'xp_500': {
      'fr': 'Expert',
      'en': 'Expert',
      'frDesc': '500 XP cumulés',
      'enDesc': '500 XP earned',
    },
  };

  String _label(BadgeInfo b, bool en) {
    final m = _i18n[b.id];
    if (m == null) return b.label;
    return en ? (m['en'] ?? b.label) : (m['fr'] ?? b.label);
  }

  String _desc(BadgeInfo b, bool en) {
    final m = _i18n[b.id];
    if (m == null) return b.description;
    return en ? (m['enDesc'] ?? b.description) : (m['frDesc'] ?? b.description);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'My badges & XP' : 'Mes badges & XP'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = (snapshot.data?.data() as Map<String, dynamic>?) ?? {};
              final int xp = (data['xp'] ?? 0) as int;
              final List<String> unlocked = List<String>.from(data['badges'] ?? []);

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF005A9C), Color(0xFFFF6B00)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.star, color: Colors.white, size: 60),
                        const SizedBox(height: 8),
                        Text('$xp XP',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          en
                              ? '${unlocked.length} / ${XpService.allBadges.length} badges unlocked'
                              : '${unlocked.length} / ${XpService.allBadges.length} badges débloqués',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    en ? 'All badges' : 'Tous les badges',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...XpService.allBadges.map((badge) {
                    final has = unlocked.contains(badge.id);
                    final unlockedBg = isDark
                        ? Colors.orange.withOpacity(0.15)
                        : const Color(0xFFFFF3E0);
                    return Card(
                      elevation: has ? 2 : 0,
                      color: has ? unlockedBg : Theme.of(context).cardColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: Text(has ? badge.emoji : '🔒',
                            style: const TextStyle(fontSize: 32)),
                        title: Text(
                          _label(badge, en),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: has
                                ? (isDark ? Colors.white : Colors.black87)
                                : Colors.grey,
                          ),
                        ),
                        subtitle: Text(
                          _desc(badge, en),
                          style: TextStyle(color: has ? Colors.grey[700] : Colors.grey),
                        ),
                        trailing: has
                            ? const Icon(Icons.verified, color: Color(0xFFFF6B00))
                            : const Icon(Icons.lock_outline, color: Colors.grey),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          ),
        );
      },
    );
  }
}