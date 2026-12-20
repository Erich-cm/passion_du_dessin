import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'course_details_page.dart';
import '../services/theme_service.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  static const Map<String, Map<String, dynamic>> _meta = {
    'autocad': {
      'titreFr': 'AutoCAD Mécanique',
      'titreEn': 'AutoCAD Mechanical',
      'subtitleFr': 'Dessin technique et cotation',
      'subtitleEn': 'Technical drawing and dimensioning',
      'niveau': 'Débutant',
      'icon': Icons.precision_manufacturing,
      'color': Color(0xFFFF6B00),
    },
    'lecture_plans': {
      'titreFr': 'Lecture de Plans',
      'titreEn': 'Blueprint Reading',
      'subtitleFr': 'Comprendre les schémas industriels',
      'subtitleEn': 'Understanding industrial drawings',
      'niveau': 'Intermédiaire',
      'icon': Icons.description_outlined,
      'color': Colors.blueAccent,
    },
    'cao': {
      'titreFr': 'Conception Mécanique (CAO)',
      'titreEn': 'Mechanical Design (CAD)',
      'subtitleFr': 'Modélisation de pièces et assemblages',
      'subtitleEn': 'Parts and assemblies modeling',
      'niveau': 'Pro',
      'icon': Icons.settings,
      'color': Colors.teal,
    },
    'solidworks': {
      'titreFr': 'SolidWorks - CAO',
      'titreEn': 'SolidWorks - CAD',
      'subtitleFr': 'Conception de pièces et assemblages 3D',
      'subtitleEn': '3D parts and assemblies design',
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
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                en ? 'Technical Courses' : 'Formations Techniques',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005A9C)),
              ),
              const SizedBox(height: 8),
              Text(
                en
                    ? 'Specialized in industrial drawing and mechanical engineering'
                    : 'Spécialisé en dessin industriel et génie mécanique',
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
                        ? 'No courses available yet.'
                        : 'Aucun cours disponible pour le moment.');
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
                      final titre = en
                          ? (meta?['titreEn'] ??
                              data['titre'] ??
                              doc.id)
                          : (meta?['titreFr'] ??
                              data['titre'] ??
                              doc.id);
                      final subtitle = en
                          ? (meta?['subtitleEn'] ??
                              data['description'] ??
                              '')
                          : (meta?['subtitleFr'] ??
                              data['description'] ??
                              '');
                      final niveau = meta?['niveau'] ??
                          data['niveau'] ??
                          'Débutant';
                      final icon =
                          meta?['icon'] as IconData? ?? Icons.school;
                      final color = meta?['color'] as Color? ??
                          const Color(0xFF005A9C);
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
                                            color: levelColor.withOpacity(0.1),
                                            border: Border.all(
                                                color: levelColor, width: 1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            _tLevel(niveau, en),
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
      },
    );
  }
}