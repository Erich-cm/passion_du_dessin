import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/theme_service.dart';

class MySubmissionsPage extends StatelessWidget {
  const MySubmissionsPage({super.key});

  Future<void> _ouvrirFichier(BuildContext context, String? fileUrl) async {
    if (fileUrl == null || fileUrl.isEmpty) return;
    final uri = Uri.parse(fileUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
            title: Text(en ? 'My submissions' : 'Mes soumissions'),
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
                return Center(
                  child: Text(en
                      ? 'You have not submitted any exercise yet.'
                      : 'Vous n\'avez encore soumis aucun exercice.'),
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
                  final titre = data['exerciseTitle'] ?? 'Exercise';
                  final fileName = data['fileName'] ?? 'file';
                  final fileUrl = data['fileUrl'] as String?;
                  final type = data['type'] ?? 'image';
                  final statut = data['statut'] ?? 'en_attente';
                  final commentaire = data['commentaire'] as String?;

                  Color statutColor;
                  String statutLabel;
                  IconData statutIcon;
                  switch (statut) {
                    case 'valide':
                      statutColor = Colors.green;
                      statutLabel = en ? 'Validated' : 'Validé';
                      statutIcon = Icons.check_circle;
                      break;
                    case 'rejete':
                      statutColor = Colors.red;
                      statutLabel = en ? 'Rejected' : 'Rejeté';
                      statutIcon = Icons.cancel;
                      break;
                    default:
                      statutColor = Colors.orange;
                      statutLabel = en ? 'Pending' : 'En attente';
                      statutIcon = Icons.hourglass_top;
                  }
                  final isPdf = type == 'pdf';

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
                              Icon(isPdf ? Icons.picture_as_pdf : Icons.image,
                                  color: isPdf ? Colors.blueAccent : Colors.teal, size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(titre,
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${en ? 'File' : 'Fichier'} : $fileName ($type)'),
                          if (fileUrl != null && fileUrl.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => _ouvrirFichier(context, fileUrl),
                              icon: const Icon(Icons.open_in_new),
                              label: Text(isPdf
                                  ? (en ? 'Open PDF' : 'Ouvrir le PDF')
                                  : (en ? 'View my work' : 'Voir mon rendu')),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(statutIcon, color: statutColor, size: 20),
                              const SizedBox(width: 6),
                              Text(statutLabel,
                                  style: TextStyle(
                                      color: statutColor, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          if (commentaire != null && commentaire.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey[800]
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${en ? 'Instructor comment' : 'Commentaire du formateur'} : $commentaire',
                                style: const TextStyle(fontStyle: FontStyle.italic),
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
      },
    );
  }
}