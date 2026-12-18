import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'exercise_page.dart';


class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});

  static const List<Map<String, String>> _courses = [
    {'id': 'autocad', 'titre': 'AutoCAD Mecanique'},
    {'id': 'solidworks', 'titre': 'SolidWorks - CAO'},
    {'id': 'cao', 'titre': 'Conception Mecanique (CAO)'},
    {'id': 'lecture_plans', 'titre': 'Lecture de Plans'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exercices pratiques',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF005A9C),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Soumettez vos dessins (image ou PDF) pour validation',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ..._courses.map((course) => _CourseExercises(
                courseId: course['id']!,
                courseTitle: course['titre']!,
              )),
        ],
      ),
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

  @override
  Widget build(BuildContext context) {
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
              final niveau = data['niveau'] ?? 'Debutant';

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
                  leading: const Icon(Icons.assignment, color: Colors.purple, size: 28),
                  title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: levelColor.withOpacity(0.1),
                          border: Border.all(color: levelColor),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          niveau,
                          style: TextStyle(
                            color: levelColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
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
  }
}