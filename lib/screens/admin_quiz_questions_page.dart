import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/theme_service.dart';

class AdminQuizQuestionsPage extends StatelessWidget {
  final String courseId;
  final String lessonId;
  final String lessonTitle;

  const AdminQuizQuestionsPage({
    super.key,
    required this.courseId,
    required this.lessonId,
    required this.lessonTitle,
  });

  CollectionReference<Map<String, dynamic>> get _questionsRef =>
      FirebaseFirestore.instance
          .collection('courses')
          .doc(courseId)
          .collection('lessons')
          .doc(lessonId)
          .collection('questions');

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'Questions • $lessonTitle' : 'Questions • $lessonTitle'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: Text(en ? 'Add a question' : 'Ajouter une question'),
            onPressed: () => _openQuestionForm(context, en: en),
          ),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _questionsRef.orderBy('ordre').snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      en
                          ? 'No questions for this quiz yet.\nTap "Add a question".'
                          : 'Aucune question pour ce QCM.\nAppuie sur « Ajouter une question ».',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final doc = docs[i];
                  return _questionCard(context, doc, doc.data(), i + 1, en);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _questionCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    Map<String, dynamic> data,
    int index,
    bool en,
  ) {
    final question = data['question'] as String? ?? '';
    final options = List<String>.from(data['options'] ?? []);
    final correct = (data['correctIndex'] ?? 0) as int;
    final ordre = data['ordre'] ?? index;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFF005A9C),
                  child: Text('$ordre',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(question,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () =>
                      _openQuestionForm(context, questionId: doc.id, existing: data, en: en),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: () => _confirmDelete(context, doc.reference, en),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(options.length, (i) {
              final letter = String.fromCharCode(65 + i);
              final isCorrect = i == correct;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 18,
                      color: isCorrect ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$letter. ${options[i]}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                          color: isCorrect ? Colors.green[700] : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, DocumentReference ref, bool en) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(en ? 'Delete this question?' : 'Supprimer cette question ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(en ? 'Cancel' : 'Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(en ? 'Delete' : 'Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.delete();
  }

  Future<void> _openQuestionForm(
    BuildContext context, {
    String? questionId,
    Map<String, dynamic>? existing,
    required bool en,
  }) async {
    final qCtrl = TextEditingController(text: existing?['question'] ?? '');
    final optCtrls = List.generate(4, (i) {
      final opts = existing?['options'];
      if (opts is List && i < opts.length) {
        return TextEditingController(text: opts[i].toString());
      }
      return TextEditingController();
    });
    final ordreCtrl =
        TextEditingController(text: (existing?['ordre'] ?? 1).toString());
    int correct = (existing?['correctIndex'] ?? 0) as int;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) {
          return AlertDialog(
            title: Text(
                questionId == null
                    ? (en ? 'New question' : 'Nouvelle question')
                    : (en ? 'Edit question' : 'Modifier la question')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: qCtrl,
                    decoration: InputDecoration(labelText: en ? 'Question' : 'Question'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(4, (i) {
                    final letter = String.fromCharCode(65 + i);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: TextField(
                        controller: optCtrls[i],
                        decoration: InputDecoration(
                          labelText: '${en ? 'Option' : 'Option'} $letter',
                          prefixIcon: IconButton(
                            icon: Icon(
                              correct == i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: correct == i ? Colors.green : Colors.grey,
                            ),
                            tooltip: en ? 'Correct answer' : 'Bonne réponse',
                            onPressed: () => setS(() => correct = i),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                  Text(
                    '${en ? 'Correct answer' : 'Bonne réponse'} : ${String.fromCharCode(65 + correct)}',
                    style: const TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: ordreCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                        labelText: en ? 'Order (number)' : 'Ordre (numéro)'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(en ? 'Cancel' : 'Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final q = qCtrl.text.trim();
                  if (q.isEmpty) return;
                  final options = optCtrls.map((c) => c.text.trim()).toList();
                  if (options.any((o) => o.isEmpty)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(en
                              ? 'Fill in all 4 options.'
                              : 'Remplis les 4 options.')),
                    );
                    return;
                  }
                  final ordre = int.tryParse(ordreCtrl.text.trim()) ?? 1;
                  final payload = {
                    'question': q,
                    'options': options,
                    'correctIndex': correct,
                    'ordre': ordre,
                  };
                  if (questionId == null) {
                    await _questionsRef.add(payload);
                  } else {
                    await _questionsRef
                        .doc(questionId)
                        .set(payload, SetOptions(merge: true));
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                    questionId == null ? (en ? 'Add' : 'Ajouter') : (en ? 'Save' : 'Enregistrer')),
              ),
            ],
          );
        },
      ),
    );
  }
}