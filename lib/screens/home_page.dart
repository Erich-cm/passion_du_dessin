import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'course_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Map<String, Map<String, String>> _courseMeta = {
    'autocad': {
      'titre': 'AutoCAD Mécanique',
      'description': 'Dessin technique et cotation',
    },
    'lecture_plans': {
      'titre': 'Lecture de Plans',
      'description': 'Comprendre les schémas industriels',
    },
    'cao': {
      'titre': 'Conception Mécanique (CAO)',
      'description': 'Modélisation de pièces et assemblages',
    },
    'solidworks': {
      'titre': 'SolidWorks - CAO',
      'description': 'Conception de pièces et assemblages 3D',
    },
  };

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(user?.uid)
                .get(),
            builder: (context, snapshot) {
              String nom = user?.email?.split('@').first ?? 'Dessinateur';
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final stored = (data['nom'] as String?)?.trim();
                if (stored != null && stored.isNotEmpty) {
                  nom = stored;
                }
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, $nom ! 👋',
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF005A9C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Prêt à apprendre de nouvelles techniques aujourd\'hui ?',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 30),
          const Text(
            'Cours populaires',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('courses').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text('Aucun cours disponible pour le moment.');
              }

              final courses = snapshot.data!.docs;

              return Column(
                children: courses.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final meta = _courseMeta[doc.id];
                  final titre = meta?['titre'] ?? (data['titre'] ?? doc.id);
                  final description =
                      meta?['description'] ?? (data['description'] ?? '');

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15.0),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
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
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF6B00).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.architecture,
                                  size: 40,
                                  color: Color(0xFFFF6B00),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      titre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      description,
                                      style: const TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.grey,
                              ),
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
