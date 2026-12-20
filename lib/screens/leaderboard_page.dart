import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/theme_service.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';

        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'XP Leaderboard' : 'Classement XP'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    en ? 'No users yet.' : 'Aucun utilisateur pour le moment.',
                  ),
                );
              }

              final users = snapshot.data!.docs.map((d) {
                final data = d.data() as Map<String, dynamic>;
                final email = data['email'] as String? ?? '';
                final nom = (data['nom'] as String?)?.trim();
                final display = (nom != null && nom.isNotEmpty)
                    ? nom
                    : (email.isNotEmpty ? email.split('@').first : 'Étudiant');
                return {
                  'uid': d.id,
                  'nom': display,
                  'xp': (data['xp'] ?? 0) as int,
                  'badges': (data['badges'] as List?)?.length ?? 0,
                };
              }).toList();

              users.sort((a, b) {
                final c = (b['xp'] as int).compareTo(a['xp'] as int);
                if (c != 0) return c;
                return (a['nom'] as String)
                    .toLowerCase()
                    .compareTo((b['nom'] as String).toLowerCase());
              });

              final myRankIndex =
                  users.indexWhere((u) => u['uid'] == currentUser?.uid);
              final myRank = myRankIndex >= 0 ? myRankIndex + 1 : null;
              final myXp = myRankIndex >= 0 ? users[myRankIndex]['xp'] as int : 0;

              final top3 = users.take(3).toList();
              final rest =
                  users.length > 3 ? users.sublist(3) : <Map<String, dynamic>>[];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Bandeau "Mon rang"
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF005A9C), Color(0xFFFF6B00)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events,
                            color: Colors.white, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                en ? 'Your rank' : 'Votre rang',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13),
                              ),
                              Text(
                                myRank != null
                                    ? '#$myRank ${en ? "of" : "sur"} ${users.length}'
                                    : (en ? 'Not ranked' : 'Non classé'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Icon(Icons.star,
                                color: Colors.white, size: 20),
                            Text(
                              '$myXp XP',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Podium (top 3)
                  if (top3.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (top3.length > 1)
                          Expanded(child: _podiumItem(top3[1], 2, 90, en)),
                        if (top3.isNotEmpty)
                          Expanded(child: _podiumItem(top3[0], 1, 120, en)),
                        if (top3.length > 2)
                          Expanded(child: _podiumItem(top3[2], 3, 70, en)),
                      ],
                    ),
                  const SizedBox(height: 20),

                  // Reste du classement
                  ...List.generate(rest.length, (i) {
                    final rank = i + 4;
                    final u = rest[i];
                    final isMe = u['uid'] == currentUser?.uid;
                    return _rowItem(context, rank, u, isMe, en);
                  }),

                  if (users.length <= 3) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        en
                            ? 'Only ${users.length} participants so far.'
                            : 'Seulement ${users.length} participant(s) pour le moment.',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _podiumItem(
      Map<String, dynamic> u, int rank, double height, bool en) {
    const colors = {
      1: Color(0xFFFFD700),
      2: Color(0xFFC0C0C0),
      3: Color(0xFFCD7F32),
    };
    final medal = rank == 1 ? '🥇' : (rank == 2 ? '🥈' : '🥉');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: colors[rank]!.withValues(alpha: 0.25),
          child: Text(
            (u['nom'] as String).substring(0, 1).toUpperCase(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          u['nom'] as String,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text('${u['xp']} XP',
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          height: height,
          width: 90,
          decoration: BoxDecoration(
            color: colors[rank],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 8),
          child: Text(medal, style: const TextStyle(fontSize: 26)),
        ),
      ],
    );
  }

  Widget _rowItem(
      BuildContext context, int rank, Map<String, dynamic> u, bool isMe, bool en) {
    return Card(
      elevation: 0,
      color: isMe
    ? (Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF005A9C).withOpacity(0.3)
        : const Color(0xFFE3F2FD))
    : Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isMe ? const Color(0xFF005A9C) : Colors.grey.shade300,
          child: Text(
            '#$rank',
            style: TextStyle(
              color: isMe ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(
          u['nom'] as String,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${u['xp']} XP · ${u['badges']} ${en ? "badges" : "badges"}',
        ),
        trailing: isMe
            ? const Chip(
                label: Text('Moi', style: TextStyle(fontSize: 11)),
                backgroundColor: Color(0xFF005A9C),
                labelStyle: TextStyle(color: Colors.white),
              )
            : null,
      ),
    );
  }
}