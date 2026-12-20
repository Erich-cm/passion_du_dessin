import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/theme_service.dart';

class MyQuizResultsPage extends StatelessWidget {
  const MyQuizResultsPage({super.key});

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final d = ts.toDate();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'My quiz results' : 'Mes résultats QCM'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('quiz_results')
                .where('userId', isEqualTo: user?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(en
                      ? 'You have not taken any quiz yet.'
                      : 'Vous n\'avez encore passé aucun QCM.'),
                );
              }
              final docs = snapshot.data!.docs.toList();
              docs.sort((a, b) {
                final da = (a.data() as Map<String, dynamic>)['date'] as Timestamp?;
                final db = (b.data() as Map<String, dynamic>)['date'] as Timestamp?;
                if (da == null || db == null) return 0;
                return db.compareTo(da);
              });

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final titre = data['quizTitle'] ?? 'Quiz';
                  final score = (data['score'] ?? 0) as int;
                  final total = (data['total'] ?? 0) as int;
                  final reussi = data['reussi'] == true;
                  final date = data['date'] as Timestamp?;
                  final statutColor = reussi ? Colors.green : Colors.red;
                  final statutLabel = reussi
                      ? (en ? 'Passed' : 'Réussi')
                      : (en ? 'Failed' : 'Échoué');
                  final statutIcon = reussi ? Icons.check_circle : Icons.cancel;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.quiz, color: Colors.teal, size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(titre,
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            en ? 'Score: $score / $total' : 'Score : $score / $total',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(statutIcon, color: statutColor, size: 20),
                              const SizedBox(width: 6),
                              Text(statutLabel,
                                  style: TextStyle(
                                      color: statutColor, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              if (date != null)
                                Text(_formatDate(date),
                                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}