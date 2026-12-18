import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ValidationPage extends StatefulWidget {
  const ValidationPage({super.key});

  @override
  State<ValidationPage> createState() => _ValidationPageState();
}

class _ValidationPageState extends State<ValidationPage> {
  String _filtreStatut = 'en_attente';

  Future<void> _changerStatut(
    BuildContext context,
    QueryDocumentSnapshot doc,
    String nouveauStatut,
  ) async {
    final data = doc.data() as Map<String, dynamic>;
    final commentController = TextEditingController();

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(nouveauStatut == 'valide' ? 'Valider le rendu' : 'Rejeter le rendu'),
        content: TextField(
          controller: commentController,
          decoration: const InputDecoration(
            labelText: 'Commentaire (optionnel)',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: nouveauStatut == 'valide' ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(nouveauStatut == 'valide' ? 'Valider' : 'Rejeter'),
          ),
        ],
      ),
    );

    if (confirmer == true) {
      final commentaire = commentController.text.trim();

      await FirebaseFirestore.instance
          .collection('submissions')
          .doc(doc.id)
          .update({
        'statut': nouveauStatut,
        'commentaire': commentaire,
        'dateValidation': FieldValue.serverTimestamp(),
      });

      // 🔔 Créer une notification pour l'étudiant
      final String? userId = data['userId'] as String?;
      if (userId != null && userId.isNotEmpty) {
        final titreExercice = data['exerciseTitle'] ?? 'Exercice';
        final bool valide = nouveauStatut == 'valide';
        await FirebaseFirestore.instance.collection('notifications').add({
          'userId': userId,
          'title': valide ? 'Exercice validé ✅' : 'Exercice rejeté ❌',
          'message': valide
              ? 'Votre rendu "$titreExercice" a été validé.'
                  '${commentaire.isNotEmpty ? ' Commentaire : $commentaire' : ''}'
              : 'Votre rendu "$titreExercice" a été rejeté.'
                  '${commentaire.isNotEmpty ? ' Commentaire : $commentaire' : ''}',
          'type': valide ? 'valide' : 'rejete',
          'read': false,
          'date': FieldValue.serverTimestamp(),
        });
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(nouveauStatut == 'valide' ? 'Rendu validé !' : 'Rendu rejeté.'),
            backgroundColor: nouveauStatut == 'valide' ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _ouvrirFichier(BuildContext context, String? fileUrl) async {
    if (fileUrl == null || fileUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun fichier disponible.')),
      );
      return;
    }
    final uri = Uri.parse(fileUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir le fichier.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation des exercices'),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFiltreChip('En attente', 'en_attente', Colors.orange),
                _buildFiltreChip('Validés', 'valide', Colors.green),
                _buildFiltreChip('Rejetés', 'rejete', Colors.red),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('submissions').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Aucune soumission pour le moment.'));
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return (data['statut'] ?? 'en_attente') == _filtreStatut;
                }).toList();

                docs.sort((a, b) {
                  final da = (a.data() as Map<String, dynamic>)['date'] as Timestamp?;
                  final db = (b.data() as Map<String, dynamic>)['date'] as Timestamp?;
                  if (da == null || db == null) return 0;
                  return db.compareTo(da);
                });

                if (docs.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun rendu avec le statut "$_filtreStatut".',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final String titre = data['exerciseTitle'] ?? 'Exercice sans titre';
                    final String email = data['userEmail'] ?? 'Email inconnu';
                    final String fileName = data['fileName'] ?? 'Fichier sans nom';
                    final String? fileUrl = data['fileUrl'];
                    final String type = data['type'] ?? 'image';
                    final String? commentaire = data['commentaire'];
                    final bool isPdf = type == 'pdf';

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
                                Icon(
                                  isPdf ? Icons.picture_as_pdf : Icons.image,
                                  color: isPdf ? Colors.blueAccent : Colors.teal,
                                  size: 28,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    titre,
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Étudiant : $email'),
                            const SizedBox(height: 4),
                            Text('Fichier : $fileName ($type)'),
                            const SizedBox(height: 10),
                            if (!isPdf && fileUrl != null && fileUrl.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  fileUrl,
                                  height: 200,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                ),
                              ),
                            if (isPdf && fileUrl != null && fileUrl.isNotEmpty)
                              TextButton.icon(
                                onPressed: () => _ouvrirFichier(context, fileUrl),
                                icon: const Icon(Icons.open_in_new),
                                label: const Text('Ouvrir le PDF'),
                              ),
                            if (commentaire != null && commentaire.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Commentaire : $commentaire',
                                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                              ),
                            ],
                            const SizedBox(height: 12),
                            if (_filtreStatut == 'en_attente')
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _changerStatut(context, doc, 'rejete'),
                                    icon: const Icon(Icons.close, color: Colors.red),
                                    label: const Text('Rejeter', style: TextStyle(color: Colors.red)),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () => _changerStatut(context, doc, 'valide'),
                                    icon: const Icon(Icons.check),
                                    label: const Text('Valider'),
                                  ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildFiltreChip(String label, String statut, Color color) {
    final bool isSelected = _filtreStatut == statut;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? color : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) {
        setState(() {
          _filtreStatut = statut;
        });
      },
    );
  }
}