import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BadgeInfo {
  final String id;
  final String label;
  final String description;
  final String emoji;

  const BadgeInfo({
    required this.id,
    required this.label,
    required this.description,
    required this.emoji,
  });
}

class XpService {
  static const List<BadgeInfo> allBadges = [
    BadgeInfo(
      id: 'welcome',
      label: 'Bienvenue',
      description: 'Compte créé sur Passion du Dessin',
      emoji: '👋',
    ),
    BadgeInfo(
      id: 'first_submission',
      label: 'Premier Rendu',
      description: '1ère soumission d\'exercice',
      emoji: '📤',
    ),
    BadgeInfo(
      id: 'qcm_3',
      label: 'As du QCM',
      description: '3 QCM réussis',
      emoji: '🎯',
    ),
    BadgeInfo(
      id: 'qcm_5',
      label: 'Maître du Quiz',
      description: '5 QCM réussis',
      emoji: '🏆',
    ),
    BadgeInfo(
      id: 'certified',
      label: 'Certifié',
      description: '1 certificat obtenu',
      emoji: '🏅',
    ),
    BadgeInfo(
      id: 'xp_100',
      label: 'Étoile Montante',
      description: '100 XP cumulés',
      emoji: '⭐',
    ),
    BadgeInfo(
      id: 'xp_500',
      label: 'Expert',
      description: '500 XP cumulés',
      emoji: '💎',
    ),
  ];

  static BadgeInfo? badgeById(String id) {
    try {
      return allBadges.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Ajoute des XP et vérifie les badges à débloquer.
  static Future<void> addXp(int points) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    await ref.set({'xp': FieldValue.increment(points)}, SetOptions(merge: true));

    await _checkBadges();
  }

  /// Vérifie tous les critères et attribue les nouveaux badges.
  static Future<void> _checkBadges() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final db = FirebaseFirestore.instance;
    final ref = db.collection('users').doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists) return;

    final data = doc.data()!;
    final int xp = (data['xp'] ?? 0) as int;
    final List<String> badges = List<String>.from(data['badges'] ?? []);
    int added = 0;

    void unlock(String id) {
      if (!badges.contains(id)) {
        badges.add(id);
        added++;
      }
    }

    // 👋 Bienvenue
    unlock('welcome');

    // ⭐ / 💎 XP
    if (xp >= 100) unlock('xp_100');
    if (xp >= 500) unlock('xp_500');

    // 📤 Premier Rendu
    final subs = await db
        .collection('submissions')
        .where('userId', isEqualTo: user.uid)
        .get();
    if (subs.docs.isNotEmpty) unlock('first_submission');

    // 🎯 / 🏆 QCM réussis
    final quizzes = await db
        .collection('quiz_results')
        .where('userId', isEqualTo: user.uid)
        .where('reussi', isEqualTo: true)
        .get();
    if (quizzes.docs.length >= 3) unlock('qcm_3');
    if (quizzes.docs.length >= 5) unlock('qcm_5');

    // 🏅 Certifié
    final certs = await db
        .collection('certificates')
        .where('userId', isEqualTo: user.uid)
        .get();
    if (certs.docs.isNotEmpty) unlock('certified');

    if (added > 0 || badges.isNotEmpty) {
      await ref.set({'badges': badges}, SetOptions(merge: true));
    }
  }
}