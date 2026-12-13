import 'package:flutter/material.dart';

class CourseDetailsPage extends StatelessWidget {
  final String courseTitle;

  const CourseDetailsPage({super.key, required this.courseTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(courseTitle),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION DÉBUTANT ---
            _buildLevelHeader('Niveau 1 : Débutant', Colors.green),
            _buildLessonTile(
              context, // <-- On passe le context ici
              title: '1. Introduction et interface',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            _buildLessonTile(
              context,
              title: '2. Les raccourcis clavier essentiels',
              type: 'pdf',
              icon: Icons.picture_as_pdf,
              color: Colors.blueAccent,
            ),
            _buildLessonTile(
              context,
              title: '3. Exercice : Première pièce simple',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 30),

            // --- SECTION INTERMÉDIAIRE ---
            _buildLevelHeader('Niveau 2 : Intermédiaire', Colors.orange),
            _buildLessonTile(
              context,
              title: '4. Les calques et la gestion des couleurs',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            _buildLessonTile(
              context,
              title: '5. Cotation avancée et tolérances',
              type: 'pdf',
              icon: Icons.picture_as_pdf,
              color: Colors.blueAccent,
            ),
            _buildLessonTile(
              context,
              title: '6. Exercice : Plan de mécanique complet',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 30),

            // --- SECTION PRO ---
            _buildLevelHeader('Niveau 3 : Pro', Colors.redAccent),
            _buildLessonTile(
              context,
              title: '7. Conception d\'un assemblage complexe',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            _buildLessonTile(
              context,
              title: '8. Normes ISO et standards industriels',
              type: 'pdf',
              icon: Icons.picture_as_pdf,
              color: Colors.blueAccent,
            ),
            _buildLessonTile(
              context,
              title: '9. Projet final : Modélisation complète',
              type: 'video',
              icon: Icons.play_circle_fill,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget pour créer les titres de sections
  Widget _buildLevelHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour les leçons (Mise à jour avec BuildContext)
  Widget _buildLessonTile(
    BuildContext context, { // <-- Ajout du BuildContext ici
    required String title,
    required String type,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(type == 'video' ? 'Vidéo' : 'Document PDF'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ouverture : $title')),
          );
        },
      ),
    );
  }
}