import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import '../services/role_service.dart';
import 'admin_quiz_questions_page.dart';

class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: RoleService.role,
      builder: (context, role, _) {
        if (role != 'teacher' && role != 'admin') {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Accès refusé'),
              backgroundColor: const Color(0xFF005A9C),
              foregroundColor: Colors.white,
            ),
            body: const Center(child: Text('Réservé au formateur.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Gestion des cours'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: 'Nouveau cours',
                onPressed: () => _openCourseForm(context),
              ),
            ],
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance.collection('courses').snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.docs.isEmpty) {
                return const Center(child: Text('Aucun cours.'));
              }
              final courses = snap.data!.docs;
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: courses.length,
                itemBuilder: (context, i) {
                  final doc = courses[i];
                  final data = doc.data() as Map<String, dynamic>;
                  return _CourseTile(courseId: doc.id, data: data);
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openCourseForm(BuildContext context) async {
    final titreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String niveau = 'Débutant';

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          title: const Text('Nouveau cours'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titreCtrl,
                decoration: const InputDecoration(labelText: 'Titre du cours'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              DropdownButtonFormField<String>(
                value: niveau,
                items: const [
                  DropdownMenuItem(value: 'Débutant', child: Text('Débutant')),
                  DropdownMenuItem(
                      value: 'Intermédiaire', child: Text('Intermédiaire')),
                  DropdownMenuItem(value: 'Pro', child: Text('Pro')),
                ],
                onChanged: (v) => setS(() => niveau = v!),
                decoration: const InputDecoration(labelText: 'Niveau'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final titre = titreCtrl.text.trim();
                if (titre.isEmpty) return;
                await FirebaseFirestore.instance.collection('courses').add({
                  'titre': titre,
                  'description': descCtrl.text.trim(),
                  'niveau': niveau,
                  'majLe': FieldValue.serverTimestamp(),
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseTile extends StatefulWidget {
  final String courseId;
  final Map<String, dynamic> data;
  const _CourseTile({required this.courseId, required this.data});

  @override
  State<_CourseTile> createState() => _CourseTileState();
}

class _CourseTileState extends State<_CourseTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final titre = widget.data['titre'] ?? widget.courseId;
    final desc = widget.data['description'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.book, color: Color(0xFF005A9C)),
            title: Text(titre,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: desc.isEmpty ? null : Text(desc),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter une leçon'),
                    onPressed: () => _openLessonForm(context),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('courses')
                        .doc(widget.courseId)
                        .collection('lessons')
                        .orderBy('ordre')
                        .snapshots(),
                    builder: (context, snap) {
                      if (!snap.hasData) return const SizedBox.shrink();
                      final docs = snap.data!.docs;
                      if (docs.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('Aucune leçon.',
                              style: TextStyle(color: Colors.grey)),
                        );
                      }
                      return Column(
                        children: docs.map((d) {
                          final data = d.data() as Map<String, dynamic>;
                          final type = data['type'] ?? 'video';
                          return ListTile(
                            dense: true,
                            title: Text(data['titre'] ?? 'Leçon'),
                            subtitle: Text(
                              '${data['niveau']} · $type · ${data['categorie']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (type == 'quiz')
                                  IconButton(
                                    icon: const Icon(Icons.quiz, size: 18),
                                    tooltip: 'Questions du QCM',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AdminQuizQuestionsPage(
                                            courseId: widget.courseId,
                                            lessonId: d.id,
                                            lessonTitle: data['titre'] ?? 'QCM',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 18),
                                  onPressed: () => _openLessonForm(
                                    context,
                                    lessonId: d.id,
                                    existing: data,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      size: 18, color: Colors.red),
                                  onPressed: () => _confirmDelete(d.reference),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(DocumentReference ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer cette leçon ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.delete();
  }

  Future<void> _openLessonForm(BuildContext context,
      {String? lessonId, Map<String, dynamic>? existing}) async {
    const cloudName = 'h4jkb7ro';
    const uploadPreset = 'passion_dessin_preset';

    final titreCtrl = TextEditingController(text: existing?['titre'] ?? '');
    final urlCtrl = TextEditingController(text: existing?['url'] ?? '');
    final ordreCtrl =
        TextEditingController(text: (existing?['ordre'] ?? 1).toString());

    String type = existing?['type'] ?? 'video';
    String niveau = existing?['niveau'] ?? 'Débutant';
    String categorie = existing?['categorie'] ?? 'Theorie';
    bool uploading = false;
    String? uploadedName;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) {
          Future<void> pickAndUpload() async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: [
                'jpg',
                'jpeg',
                'png',
                'gif',
                'pdf',
                'mp4',
                'mov',
                'webm',
                'mkv'
              ],
              withData: true,
            );
            if (result == null || result.files.single.bytes == null) return;
            final file = result.files.single;
            setS(() {
              uploading = true;
              uploadedName = file.name;
            });
            try {
              final uri = Uri.parse(
                  'https://api.cloudinary.com/v1_1/$cloudName/auto/upload');
              final req = http.MultipartRequest('POST', uri);
              req.fields['upload_preset'] = uploadPreset;
              req.files.add(http.MultipartFile.fromBytes(
                'file',
                file.bytes!,
                filename: file.name,
              ));
              final streamed =
                  await req.send().timeout(const Duration(seconds: 180));
              final resp = await http.Response.fromStream(streamed);
              if (resp.statusCode != 200) {
                throw Exception('HTTP ${resp.statusCode}');
              }
              final data = jsonDecode(resp.body);
              final url = data['secure_url'] as String;
              urlCtrl.text = url;
              setS(() => uploading = false);
            } catch (e) {
              setS(() => uploading = false);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Échec upload : $e'),
                      backgroundColor: Colors.red),
                );
              }
            }
          }

          final bool needsMedia =
              type == 'video' || type == 'pdf' || type == 'image';

          return AlertDialog(
            title:
                Text(lessonId == null ? 'Nouvelle leçon' : 'Modifier la leçon'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titreCtrl,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: type,
                    items: const [
                      DropdownMenuItem(value: 'video', child: Text('Vidéo')),
                      DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                      DropdownMenuItem(value: 'image', child: Text('Image')),
                      DropdownMenuItem(
                          value: 'exercise', child: Text('Exercice')),
                      DropdownMenuItem(value: 'quiz', child: Text('QCM')),
                    ],
                    onChanged: (v) => setS(() => type = v!),
                    decoration: const InputDecoration(labelText: 'Type'),
                  ),
                  DropdownButtonFormField<String>(
                    value: niveau,
                    items: const [
                      DropdownMenuItem(
                          value: 'Débutant', child: Text('Débutant')),
                      DropdownMenuItem(
                          value: 'Intermédiaire',
                          child: Text('Intermédiaire')),
                      DropdownMenuItem(value: 'Pro', child: Text('Pro')),
                    ],
                    onChanged: (v) => setS(() => niveau = v!),
                    decoration: const InputDecoration(labelText: 'Niveau'),
                  ),
                  DropdownButtonFormField<String>(
                    value: categorie,
                    items: const [
                      DropdownMenuItem(
                          value: 'Theorie', child: Text('Théorie')),
                      DropdownMenuItem(
                          value: 'Exercices', child: Text('Exercices')),
                      DropdownMenuItem(
                          value: 'Evaluation',
                          child: Text('Évaluation (QCM)')),
                    ],
                    onChanged: (v) => setS(() => categorie = v!),
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                  ),
                  TextField(
                    controller: ordreCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Ordre (numéro)'),
                  ),
                  if (needsMedia) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: uploading ? null : pickAndUpload,
                      icon: uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file),
                      label: Text(uploading
                          ? 'Téléversement...'
                          : 'Choisir un fichier (vidéo, PDF, image)'),
                    ),
                    if (uploadedName != null && !uploading)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 16),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                uploadedName!,
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: urlCtrl,
                      decoration: InputDecoration(
                        labelText:
                            'URL ${type == 'video' ? 'vidéo' : (type == 'pdf' ? 'PDF' : 'image')} (auto ou manuelle)',
                      ),
                    ),
                  ],
                  if (type == 'exercise')
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        'L\'étudiant enverra une image ou un PDF.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  if (type == 'quiz')
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Après enregistrement, clique sur l\'icône QCM pour ajouter les questions.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: uploading
                    ? null
                    : () async {
                        final titre = titreCtrl.text.trim();
                        if (titre.isEmpty) return;
                        final ordre = int.tryParse(ordreCtrl.text.trim()) ?? 1;
                        final url = urlCtrl.text.trim();
                        if (needsMedia && url.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Choisis un fichier ou colle une URL.')),
                          );
                          return;
                        }

                        final payload = <String, dynamic>{
                          'titre': titre,
                          'type': type,
                          'niveau': niveau,
                          'categorie': categorie,
                          'ordre': ordre,
                        };
                        if (needsMedia && url.isNotEmpty) {
                          payload['url'] = url;
                        }

                        final ref = FirebaseFirestore.instance
                            .collection('courses')
                            .doc(widget.courseId)
                            .collection('lessons');

                        if (lessonId == null) {
                          await ref.add(payload);
                        } else {
                          await ref
                              .doc(lessonId)
                              .set(payload, SetOptions(merge: true));
                        }

                        if (context.mounted) Navigator.pop(context);
                      },
                child: Text(lessonId == null ? 'Ajouter' : 'Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }
}