import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MySubmissionsPage extends StatelessWidget {
  const MySubmissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes soumissions'),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('submissions')
            .where('userId', isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Vous n\'avez encore soumis aucun exercice.'),
            );
          }

          final docs = snapshot.data!.docs.toList();

          // Tri du plus récent au plus ancien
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

              final String titre = data['exerciseTitle'] ?? 'Exercice';
              final String fileName = data['fileName'] ?? 'Fichier';
              final String type = data['type'] ?? 'image';
              final String statut = data['statut'] ?? 'en_attente';
              final String? commentaire = data['commentaire'];

              Color statutColor;
              String statutLabel;
              IconData statutIcon;

              switch (statut) {
                case 'valide':
                  statutColor = Colors.green;
                  statutLabel = 'Validé';
                  statutIcon = Icons.check_circle;
                  break;
                case 'rejete':
                  statutColor = Colors.red;
                  statutLabel = 'Rejeté';
                  statutIcon = Icons.cancel;
                  break;
                default:
                  statutColor = Colors.orange;
                  statutLabel = 'En attente';
                  statutIcon = Icons.hourglass_top;
              }

              final bool isPdf = type == 'pdf';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isPdf ? Icons.picture_as_pdf : Icons.image,
                            color: isPdf ? Colors.blueAccent : Colors.teal,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              titre,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Fichier : $fileName ($type)'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(statutIcon, color: statutColor, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            statutLabel,
                            style: TextStyle(
                              color: statutColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (commentaire != null && commentaire.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Commentaire du formateur : $commentaire',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
