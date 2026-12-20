import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/xp_service.dart';

class MyBadgesPage extends StatelessWidget {
  const MyBadgesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes badges & XP'),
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
          final List<String> unlocked =
              List<String>.from(data['badges'] ?? []);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Carte XP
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
                    Text(
                      '$xp XP',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${unlocked.length} / ${XpService.allBadges.length} badges débloqués',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Tous les badges',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...XpService.allBadges.map((badge) {
                final bool has = unlocked.contains(badge.id);
                return Card(
                  elevation: has ? 2 : 0,
                  color: has
    ? (Theme.of(context).brightness == Brightness.dark
        ? Colors.orange.withOpacity(0.15)
        : const Color(0xFFFFF3E0))
    : Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Text(
                      has ? badge.emoji : '🔒',
                      style: const TextStyle(fontSize: 32),
                    ),
                    title: Text(
                      badge.label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                       color: has
    ? (Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black87)
    : Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      badge.description,
                      style: TextStyle(
                        color: has ? Colors.grey[700] : Colors.grey,
                      ),
                    ),
                    trailing: has
                        ? const Icon(Icons.verified,
                            color: Color(0xFFFF6B00))
                        : const Icon(Icons.lock_outline, color: Colors.grey),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}