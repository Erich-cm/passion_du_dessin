import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'exercise_page.dart';
import '../services/theme_service.dart';

class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  static const Map<String, Map<String, String>> _titles = {
    'autocad': {'fr': 'AutoCAD Mécanique', 'en': 'AutoCAD Mechanical'},
    'solidworks': {'fr': 'SolidWorks - CAO', 'en': 'SolidWorks - CAD'},
    'cao': {'fr': 'Conception Mécanique (CAO)', 'en': 'Mechanical Design (CAD)'},
    'lecture_plans': {'fr': 'Lecture de Plans', 'en': 'Blueprint Reading'},
  };

  static const List<String> _order = [
    'autocad',
    'solidworks',
    'cao',
    'lecture_plans'
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                en ? 'Practical exercises' : 'Exercices pratiques',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005A9C)),
              ),
              const SizedBox(height: 8),
              Text(
                en
                    ? 'Submit your drawings (image or PDF) for validation'
                    : 'Soumettez vos dessins (image ou PDF) pour validation',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection('courses').snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snap.hasData || snap.data!.docs.isEmpty) {
                    return Text(en
                        ? 'No courses available.'
                        : 'Aucun cours disponible.');
                  }
                  final docs = snap.data!.docs.toList();
                  docs.sort((a, b) {
                    final ia = _order.indexOf(a.id);
                    final ib = _order.indexOf(b.id);
                    if (ia != -1 && ib != -1) return ia.compareTo(ib);
                    if (ia != -1) return -1;
                    if (ib != -1) return 1;
                    return a.id.compareTo(b.id);
                  });
                  return Column(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final titles = _titles[doc.id];
                      final titre = titles?[en ? 'en' : 'fr'] ??
                          data['titre'] ??
                          doc.id;
                      return _CourseExercises(
                        courseId: doc.id,
                        courseTitle: titre,
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CourseExercises extends StatelessWidget {
  final String courseId;
  final String courseTitle;

  const _CourseExercises({
    required this.courseId,
    required this.courseTitle,
  });

  String _tLevel(String niveau, bool en) {
    if (!en) return niveau;
    if (niveau == 'Débutant') return 'Beginner';
    if (niveau == 'Intermédiaire') return 'Intermediate';
    return niveau;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('courses')
              .doc(courseId)
              .collection('lessons')
              .where('type', isEqualTo: 'exercise')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const SizedBox.shrink();
            }
            final exercises = snapshot.data!.docs.toList()
              ..sort((a, b) {
                final oa = (a.data() as Map<String, dynamic>)['ordre'] ?? 0;
                final ob = (b.data() as Map<String, dynamic>)['ordre'] ?? 0;
                return (oa as int).compareTo(ob as int);
              });
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, bottom: 8.0),
                  child: Text(
                    courseTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005A9C),
                    ),
                  ),
                ),
                ...exercises.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final titre = data['titre'] ?? 'Exercice';
                  final niveau = data['niveau'] ?? 'Débutant';
                  Color levelColor = Colors.green;
                  if (niveau == 'Intermédiaire') levelColor = Colors.orange;
                  if (niveau == 'Pro') levelColor = Colors.redAccent;
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.assignment,
                          color: Colors.purple, size: 28),
                      title: Text(titre,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: levelColor.withOpacity(0.1),
                              border: Border.all(color: levelColor),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _tLevel(niveau, en),
                              style: TextStyle(
                                color: levelColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing:
                          const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExercisePage(
                              title: titre,
                              courseId: courseId,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
            );
          },
        );
      },
    );
  }
}