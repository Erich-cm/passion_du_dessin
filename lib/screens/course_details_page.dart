import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'video_player_page.dart';
import 'quiz_page.dart';
import 'exercise_page.dart';
import '../services/theme_service.dart';

class CourseDetailsPage extends StatelessWidget {
  final String courseTitle;
  final String courseId;

  const CourseDetailsPage({
    super.key,
    required this.courseTitle,
    required this.courseId,
  });

  static const List<String> _levelOrder = ['Débutant', 'Intermédiaire', 'Pro'];

  Color _levelColor(String niveau) {
    switch (niveau) {
      case 'Débutant':
        return Colors.green;
      case 'Intermédiaire':
        return Colors.orange;
      default:
        return Colors.redAccent;
    }
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Theorie':
        return Colors.blueAccent;
      case 'Exercices':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  String _categoryLabel(String cat, bool en) {
    switch (cat) {
      case 'Theorie':
        return en ? 'Theory (Courses & PDF)' : 'Théorie (Cours & PDF)';
      case 'Exercices':
        return en ? 'Practical exercises' : 'Exercices pratiques';
      default:
        return en ? 'Assessment (Quiz)' : 'Évaluation (QCM)';
    }
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Theorie':
        return Icons.menu_book;
      case 'Exercices':
        return Icons.build;
      default:
        return Icons.quiz;
    }
  }

  String _levelLabel(String niveau, bool en) {
    if (!en) return 'Niveau : $niveau';
    if (niveau == 'Débutant') return 'Level: Beginner';
    if (niveau == 'Intermédiaire') return 'Level: Intermediate';
    return 'Level: Pro';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return Scaffold(
          appBar: AppBar(
            title: Text(courseTitle),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('courses')
                .doc(courseId)
                .collection('lessons')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      en
                          ? 'No lessons for this course yet.'
                          : 'Aucune leçon pour ce cours pour le moment.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final lessonsWithId = snapshot.data!.docs.map((d) {
                final data = d.data() as Map<String, dynamic>;
                return {'id': d.id, ...data};
              }).toList()
                ..sort((a, b) =>
                    (a['ordre'] ?? 0).compareTo(b['ordre'] ?? 0));

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final level in _levelOrder) ...[
                      if (lessonsWithId.any((l) => l['niveau'] == level)) ...[
                        _buildLevelHeader(
                            _levelLabel(level, en), _levelColor(level)),
                        for (final cat in [
                          'Theorie',
                          'Exercices',
                          'Evaluation'
                        ]) ...[
                          if (lessonsWithId.any((l) =>
                              l['niveau'] == level &&
                              l['categorie'] == cat)) ...[
                            _buildSubCategoryHeader(
                              _categoryLabel(cat, en),
                              _categoryIcon(cat),
                              _categoryColor(cat),
                            ),
                            for (final lesson in lessonsWithId.where((l) =>
                                l['niveau'] == level &&
                                l['categorie'] == cat)) ...[
                              _buildLessonTile(
                                context,
                                lessonId: lesson['id'],
                                title: lesson['titre'] ?? 'Lesson',
                                type: lesson['type'] ?? 'video',
                                url: lesson['url'],
                                en: en,
                              ),
                            ],
                          ],
                        ],
                        const SizedBox(height: 24),
                      ],
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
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
                color: color, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 10),
          Text(title,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color)),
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
    required String lessonId,
    required String title,
    required String type,
    String? url,
    required bool en,
  }) {
    IconData icon;
    Color color;
    String subtitle;

    switch (type) {
      case 'video':
        icon = Icons.play_circle_fill;
        color = Colors.redAccent;
        subtitle = en ? 'Video' : 'Vidéo';
        break;
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.blueAccent;
        subtitle = en ? 'PDF document' : 'Document PDF';
        break;
      case 'image':
        icon = Icons.image;
        color = Colors.teal;
        subtitle = en ? 'Image' : 'Image';
        break;
      case 'exercise':
        icon = Icons.assignment;
        color = Colors.purple;
        subtitle = en ? 'Practical exercise' : 'Exercice pratique';
        break;
      case 'quiz':
        icon = Icons.quiz;
        color = Colors.teal;
        subtitle = en ? 'Quiz' : 'QCM (Quiz)';
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.grey;
        subtitle = en ? 'File' : 'Fichier';
    }

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: color, size: 30),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () async {
          if (type == 'video') {
            final videoUrl = (url != null && url.isNotEmpty)
                ? url
                : 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      VideoPlayerPage(title: title, videoUrl: videoUrl)),
            );
          } else if (type == 'pdf') {
            final pdfLink = (url != null && url.isNotEmpty)
                ? url
                : 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';
            final pdfUri = Uri.parse(pdfLink);
            if (await canLaunchUrl(pdfUri)) {
              await launchUrl(pdfUri, mode: LaunchMode.platformDefault);
            }
          } else if (type == 'image') {
            if (url != null && url.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        ImageViewerPage(title: title, imageUrl: url)),
              );
            }
          } else if (type == 'exercise') {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      ExercisePage(title: title, courseId: courseId)),
            );
          } else if (type == 'quiz') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizPage(
                  quizTitle: title,
                  courseId: courseId,
                  lessonId: lessonId,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class ImageViewerPage extends StatelessWidget {
  final String title;
  final String imageUrl;
  const ImageViewerPage(
      {super.key, required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (_, __, ___) => const Center(
              child: Text(
                'Impossible de charger l\'image.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}