import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Pour ouvrir les liens
import 'video_player_page.dart'; // Pour le lecteur vidéo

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
            _buildLevelHeader('Niveau 1 : Débutant', Colors.green),
            _buildLessonTile(
              context,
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

  // La fonction avec le onTap asynchrone
  Widget _buildLessonTile(
    BuildContext context, {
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
        onTap: () async { // <-- Le mot "async" est important ici
          if (type == 'video') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VideoPlayerPage(
                  title: title,
                  videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
                ),
              ),
            );
          } else {
            // Ouvre le PDF dans le navigateur
           final Uri pdfUri = Uri.parse('https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf');
            if (await canLaunchUrl(pdfUri)) {
              await launchUrl(pdfUri, mode: LaunchMode.platformDefault);
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Impossible d\'ouvrir le lien du PDF')),
                );
              }
            }
          }
        },
      ),
    );
  }
}