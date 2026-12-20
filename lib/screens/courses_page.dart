import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'course_details_page.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  static const Map<String, Map<String, dynamic>> _meta = {
    'autocad': {
      'titre': 'AutoCAD Mécanique',
      'subtitle': 'Dessin technique et cotation',
      'niveau': 'Débutant',
      'icon': Icons.precision_manufacturing,
      'color': Color(0xFFFF6B00),
    },
    'lecture_plans': {
      'titre': 'Lecture de Plans',
      'subtitle': 'Comprendre les schémas industriels',
      'niveau': 'Intermédiaire',
      'icon': Icons.description_outlined,
      'color': Colors.blueAccent,
    },
    'cao': {
      'titre': 'Conception Mécanique (CAO)',
      'subtitle': 'Modélisation de pièces et assemblages',
      'niveau': 'Pro',
      'icon': Icons.settings,
      'color': Colors.teal,
    },
    'solidworks': {
      'titre': 'SolidWorks - CAO',
      'subtitle': 'Conception de pièces et assemblages 3D',
      'niveau': 'Intermédiaire',
      'icon': Icons.view_in_ar,
      'color': Colors.deepPurple,
    },
  };

  static const List<String> _order = [
    'autocad',
    'lecture_plans',
    'cao',
    'solidworks'
  ];

  Color _levelColor(String? niveau) {
    if (niveau == 'Pro') return Colors.redAccent;
    if (niveau == 'Intermédiaire') return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Formations Techniques',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005A9C)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Spécialisé en dessin industriel et génie mécanique',
            style: TextStyle(fontSize: 14, color: Colors.grey),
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
                return const Text('Aucun cours disponible pour le moment.');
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
                  final meta = _meta[doc.id];
                  final titre = meta?['titre'] ?? data['titre'] ?? doc.id;
                  final subtitle =
                      meta?['subtitle'] ?? data['description'] ?? '';
                  final niveau = meta?['niveau'] ??
                      data['niveau'] ??
                      'Débutant';
                  final icon =
                      meta?['icon'] as IconData? ?? Icons.school;
                  final color =
                      meta?['color'] as Color? ?? const Color(0xFF005A9C);
                  final levelColor = _levelColor(niveau);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15.0),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CourseDetailsPage(
                                courseTitle: titre,
                                courseId: doc.id,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(15),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(icon, size: 35, color: color),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(titre,
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(subtitle,
                                        style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color:
                                            levelColor.withOpacity(0.1),
                                        border: Border.all(
                                            color: levelColor, width: 1),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        niveau,
                                        style: TextStyle(
                                          color: levelColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 16, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}