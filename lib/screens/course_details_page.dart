import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'video_player_page.dart';
import 'quiz_page.dart';
import 'exercise_page.dart'; // <-- Import de la nouvelle page d'exercice

class CourseDetailsPage extends StatelessWidget {
  final String courseTitle;
  final String courseId;

  const CourseDetailsPage({
    super.key,
    required this.courseTitle,
    required this.courseId,
  });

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
            // ==========================================
            // NIVEAU 1 : DÉBUTANT
            // ==========================================
            _buildLevelHeader('Niveau 1 : Débutant', Colors.green),

            _buildSubCategoryHeader('Théorie (Cours & PDF)', Icons.menu_book, Colors.green),
            _buildLessonTile(
              context,
              title: '1. Introduction et interface AutoCAD',
              type: 'video',
            ),
            _buildLessonTile(
              context,
              title: '2. Les raccourcis clavier essentiels',
              type: 'pdf',
            ),

            _buildSubCategoryHeader('Exercices pratiques', Icons.build, Colors.purple),
            _buildLessonTile(
              context,
              title: 'Exercice 1 : Tracer une pièce simple',
              type: 'exercise',
            ),

            _buildSubCategoryHeader('Évaluation (QCM)', Icons.quiz, Colors.teal),
            _buildLessonTile(
              context,
              title: 'QCM : Valider les bases',
              type: 'quiz',
            ),

            const SizedBox(height: 30),

            // ==========================================
            // NIVEAU 2 : INTERMÉDIAIRE
            // ==========================================
            _buildLevelHeader('Niveau 2 : Intermédiaire', Colors.orange),

            _buildSubCategoryHeader('Théorie (Cours & PDF)', Icons.menu_book, Colors.orange),
            _buildLessonTile(
              context,
              title: '3. Les calques et la gestion des couleurs',
              type: 'video',
            ),
            _buildLessonTile(
              context,
              title: '4. Cotation avancée et tolérances',
              type: 'pdf',
            ),

            _buildSubCategoryHeader('Exercices pratiques', Icons.build, Colors.purple),
            _buildLessonTile(
              context,
              title: 'Exercice 2 : Plan de mécanique complet',
              type: 'exercise',
            ),

            _buildSubCategoryHeader('Évaluation (QCM)', Icons.quiz, Colors.teal),
            _buildLessonTile(
              context,
              title: 'QCM : Les calques et cotations',
              type: 'quiz',
            ),

            const SizedBox(height: 30),

            // ==========================================
            // NIVEAU 3 : PRO
            // ==========================================
            _buildLevelHeader('Niveau 3 : Pro', Colors.redAccent),

            _buildSubCategoryHeader('Théorie (Cours & PDF)', Icons.menu_book, Colors.redAccent),
            _buildLessonTile(
              context,
              title: '5. Conception d\'un assemblage complexe',
              type: 'video',
            ),
            _buildLessonTile(
              context,
              title: '6. Normes ISO et standards industriels',
              type: 'pdf',
            ),

            _buildSubCategoryHeader('Exercices pratiques', Icons.build, Colors.purple),
            _buildLessonTile(
              context,
              title: 'Exercice final : Projet complet',
              type: 'exercise',
            ),

            _buildSubCategoryHeader('Évaluation (QCM)', Icons.quiz, Colors.teal),
            _buildLessonTile(
              context,
              title: 'QCM Final : Certification',
              type: 'quiz',
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 10.0),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategoryHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, bottom: 8.0, left: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color.withOpacity(0.9),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTile(
    BuildContext context, {
    required String title,
    required String type,
  }) {
    IconData icon;
    Color color;
    String subtitle;

    switch (type) {
      case 'video':
        icon = Icons.play_circle_fill;
        color = Colors.redAccent;
        subtitle = 'Vidéo';
        break;
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.blueAccent;
        subtitle = 'Document PDF';
        break;
      case 'exercise':
        icon = Icons.assignment;
        color = Colors.purple;
        subtitle = 'Exercice pratique';
        break;
      case 'quiz':
        icon = Icons.quiz;
        color = Colors.teal;
        subtitle = 'QCM (Quiz)';
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.grey;
        subtitle = 'Fichier';
    }

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () async {
          if (type == 'video') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VideoPlayerPage(
                  title: title,
                  videoUrl:
                      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
                ),
              ),
            );
          } else if (type == 'pdf') {
            final Uri pdfUri = Uri.parse(
              'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
            );
            if (await canLaunchUrl(pdfUri)) {
              await launchUrl(pdfUri, mode: LaunchMode.platformDefault);
            }
          } else if (type == 'exercise') {
            // OUVERTURE DE LA VRAIE PAGE D'EXERCICE
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExercisePage(
                  title: title,
                  courseId: courseId,
                ),
              ),
            );
          } else if (type == 'quiz') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizPage(quizTitle: title),
              ),
            );
          }
        },
      ),
    );
  }
}