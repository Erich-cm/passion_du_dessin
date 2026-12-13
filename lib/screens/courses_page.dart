import 'package:flutter/material.dart';
import 'course_details_page.dart'; // <-- L'IMPORT EST ICI

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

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
              color: Color(0xFF005A9C), 
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Spécialisé en dessin industriel et génie mécanique',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          _buildCourseCard(
            context,
            title: 'AutoCAD Mécanique',
            subtitle: 'Dessin technique et cotation',
            level: 'Débutant',
            levelColor: Colors.green,
            icon: Icons.precision_manufacturing, 
            color: const Color(0xFFFF6B00), 
          ),
          const SizedBox(height: 15),
          _buildCourseCard(
            context,
            title: 'Lecture de Plans',
            subtitle: 'Comprendre les schémas industriels',
            level: 'Intermédiaire',
            levelColor: Colors.orange,
            icon: Icons.description_outlined, 
            color: Colors.blueAccent,
          ),
          const SizedBox(height: 15),
          _buildCourseCard(
            context,
            title: 'Conception Mécanique (CAO)',
            subtitle: 'Modélisation de pièces et assemblages',
            level: 'Pro',
            levelColor: Colors.redAccent,
            icon: Icons.settings, 
            color: Colors.teal, 
          ),
          const SizedBox(height: 15),
          _buildCourseCard(
            context,
            title: 'SolidWorks - CAO',
            subtitle: 'Conception de pièces et assemblages 3D',
            level: 'Intermédiaire',
            levelColor: Colors.orange,
            icon: Icons.view_in_ar, 
            color: Colors.deepPurple, 
          ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String level,
    required Color levelColor,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // ACTION AU CLIC : Ouvre la page de détails
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailsPage(courseTitle: title),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: levelColor.withOpacity(0.1),
                        border: Border.all(color: levelColor, width: 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        level,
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
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}