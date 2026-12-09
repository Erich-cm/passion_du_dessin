import 'package:flutter/material.dart';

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
              color: Color(0xFF005A9C), // Notre bleu
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Spécialisé en dessin industriel et génie mécanique',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // Liste des cours techniques
          _buildCourseCard(
            context, // On passe le contexte ici
            title: 'AutoCAD Mécanique',
            subtitle: 'Dessin technique et cotation',
            icon: Icons.precision_manufacturing, 
            color: const Color(0xFFFF6B00), // Orange
          ),
          const SizedBox(height: 15),
          
          _buildCourseCard(
            context,
            title: 'Lecture de Plans',
            subtitle: 'Comprendre les schémas industriels',
            icon: Icons.description_outlined, 
            color: Colors.blueAccent,
          ),
          const SizedBox(height: 15),

          _buildCourseCard(
            context,
            title: 'Conception Mécanique (CAO)',
            subtitle: 'Modélisation de pièces et assemblages',
            icon: Icons.settings, 
            color: Colors.teal, 
          ),
        ],
      ),
    );
  }

  // La fonction qui crée les cartes (on ajoute BuildContext ici)
  Widget _buildCourseCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ouverture du cours : $title')),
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
                      style: const TextStyle(color: Colors.grey),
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