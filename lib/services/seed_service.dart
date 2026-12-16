import 'package:cloud_firestore/cloud_firestore.dart';

class SeedService {
  static Future<void> seedAllCourses() async {
    final db = FirebaseFirestore.instance;

    final Map<String, List<Map<String, dynamic>>> data = {
      'autocad': [
        {'id': 'auto_1', 'titre': '1. Introduction et interface AutoCAD', 'type': 'video', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 1},
        {'id': 'auto_2', 'titre': '2. Les raccourcis clavier essentiels', 'type': 'pdf', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 2},
        {'id': 'auto_3', 'titre': 'Exercice 1 : Tracer une pièce simple', 'type': 'exercise', 'niveau': 'Débutant', 'categorie': 'Exercices', 'ordre': 3},
        {'id': 'auto_4', 'titre': 'QCM : Valider les bases AutoCAD', 'type': 'quiz', 'niveau': 'Débutant', 'categorie': 'Evaluation', 'ordre': 4},
        {'id': 'auto_5', 'titre': '3. Les calques et la gestion des couleurs', 'type': 'video', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 5},
        {'id': 'auto_6', 'titre': '4. Cotation avancée et tolérances', 'type': 'pdf', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 6},
        {'id': 'auto_7', 'titre': 'Exercice 2 : Plan de mécanique complet', 'type': 'exercise', 'niveau': 'Intermédiaire', 'categorie': 'Exercices', 'ordre': 7},
        {'id': 'auto_8', 'titre': 'QCM : Les calques et cotations', 'type': 'quiz', 'niveau': 'Intermédiaire', 'categorie': 'Evaluation', 'ordre': 8},
        {'id': 'auto_9', 'titre': '5. Conception d\'un assemblage complexe', 'type': 'video', 'niveau': 'Pro', 'categorie': 'Theorie', 'ordre': 9},
        {'id': 'auto_10', 'titre': '6. Normes ISO et standards industriels', 'type': 'pdf', 'niveau': 'Pro', 'categorie': 'Theorie', 'ordre': 10},
        {'id': 'auto_11', 'titre': 'Exercice final : Projet complet', 'type': 'exercise', 'niveau': 'Pro', 'categorie': 'Exercices', 'ordre': 11},
        {'id': 'auto_12', 'titre': 'QCM Final : Certification AutoCAD', 'type': 'quiz', 'niveau': 'Pro', 'categorie': 'Evaluation', 'ordre': 12},
      ],
      'solidworks': [
        {'id': 'sw_1', 'titre': '1. Découvrir l\'interface SolidWorks', 'type': 'video', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 1},
        {'id': 'sw_2', 'titre': '2. Esquisses 2D et contraintes', 'type': 'pdf', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 2},
        {'id': 'sw_3', 'titre': 'Exercice 1 : Esquisse d\'une plaque', 'type': 'exercise', 'niveau': 'Débutant', 'categorie': 'Exercices', 'ordre': 3},
        {'id': 'sw_4', 'titre': 'QCM : Bases de SolidWorks', 'type': 'quiz', 'niveau': 'Débutant', 'categorie': 'Evaluation', 'ordre': 4},
        {'id': 'sw_5', 'titre': '3. Extrusion et révolution', 'type': 'video', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 5},
        {'id': 'sw_6', 'titre': '4. Assemblages simples', 'type': 'pdf', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 6},
        {'id': 'sw_7', 'titre': 'Exercice 2 : Support mécanique en 3D', 'type': 'exercise', 'niveau': 'Intermédiaire', 'categorie': 'Exercices', 'ordre': 7},
        {'id': 'sw_8', 'titre': 'QCM : Modélisation 3D', 'type': 'quiz', 'niveau': 'Intermédiaire', 'categorie': 'Evaluation', 'ordre': 8},
        {'id': 'sw_9', 'titre': '5. Mise en plan et nomenclature', 'type': 'video', 'niveau': 'Pro', 'categorie': 'Theorie', 'ordre': 9},
        {'id': 'sw_10', 'titre': 'Exercice final : Assemblage complet', 'type': 'exercise', 'niveau': 'Pro', 'categorie': 'Exercices', 'ordre': 10},
        {'id': 'sw_11', 'titre': 'QCM Final : Certification SolidWorks', 'type': 'quiz', 'niveau': 'Pro', 'categorie': 'Evaluation', 'ordre': 11},
      ],
      'cao': [
        {'id': 'cao_1', 'titre': '1. Principes de la conception mécanique', 'type': 'video', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 1},
        {'id': 'cao_2', 'titre': '2. Chaînes de cotes et jeux fonctionnels', 'type': 'pdf', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 2},
        {'id': 'cao_3', 'titre': 'Exercice 1 : Calcul de chaîne de cotes', 'type': 'exercise', 'niveau': 'Débutant', 'categorie': 'Exercices', 'ordre': 3},
        {'id': 'cao_4', 'titre': 'QCM : Principes de base CAO', 'type': 'quiz', 'niveau': 'Débutant', 'categorie': 'Evaluation', 'ordre': 4},
        {'id': 'cao_5', 'titre': '3. Liaisons mécaniques et degrés de liberté', 'type': 'video', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 5},
        {'id': 'cao_6', 'titre': 'Exercice 2 : Modélisation d\'un arbre', 'type': 'exercise', 'niveau': 'Intermédiaire', 'categorie': 'Exercices', 'ordre': 6},
        {'id': 'cao_7', 'titre': 'QCM : Liaisons et assemblages', 'type': 'quiz', 'niveau': 'Intermédiaire', 'categorie': 'Evaluation', 'ordre': 7},
        {'id': 'cao_8', 'titre': '4. Optimisation et tolérances dimensionnelles', 'type': 'video', 'niveau': 'Pro', 'categorie': 'Theorie', 'ordre': 8},
        {'id': 'cao_9', 'titre': 'Exercice final : Réducteur épicycloïdal', 'type': 'exercise', 'niveau': 'Pro', 'categorie': 'Exercices', 'ordre': 9},
        {'id': 'cao_10', 'titre': 'QCM Final : Conception mécanique', 'type': 'quiz', 'niveau': 'Pro', 'categorie': 'Evaluation', 'ordre': 10},
      ],
      'lecture_plans': [
        {'id': 'lp_1', 'titre': '1. Vues orthogonales et projection', 'type': 'video', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 1},
        {'id': 'lp_2', 'titre': '2. Symboles de surface et états', 'type': 'pdf', 'niveau': 'Débutant', 'categorie': 'Theorie', 'ordre': 2},
        {'id': 'lp_3', 'titre': 'Exercice 1 : Identifier les vues d\'une pièce', 'type': 'exercise', 'niveau': 'Débutant', 'categorie': 'Exercices', 'ordre': 3},
        {'id': 'lp_4', 'titre': 'QCM : Lecture de base', 'type': 'quiz', 'niveau': 'Débutant', 'categorie': 'Evaluation', 'ordre': 4},
        {'id': 'lp_5', 'titre': '3. Coupes et sections', 'type': 'video', 'niveau': 'Intermédiaire', 'categorie': 'Theorie', 'ordre': 5},
        {'id': 'lp_6', 'titre': 'Exercice 2 : Analyse d\'un plan d\'ensemble', 'type': 'exercise', 'niveau': 'Intermédiaire', 'categorie': 'Exercices', 'ordre': 6},
        {'id': 'lp_7', 'titre': 'QCM : Coupes et sections', 'type': 'quiz', 'niveau': 'Intermédiaire', 'categorie': 'Evaluation', 'ordre': 7},
        {'id': 'lp_8', 'titre': '4. Normes ISO et tolérances géométriques', 'type': 'pdf', 'niveau': 'Pro', 'categorie': 'Theorie', 'ordre': 8},
        {'id': 'lp_9', 'titre': 'Exercice final : Plan complet normalisé', 'type': 'exercise', 'niveau': 'Pro', 'categorie': 'Exercices', 'ordre': 9},
        {'id': 'lp_10', 'titre': 'QCM Final : Lecture avancée', 'type': 'quiz', 'niveau': 'Pro', 'categorie': 'Evaluation', 'ordre': 10},
      ],
    };

    for (final entry in data.entries) {
      final courseRef = db.collection('courses').doc(entry.key);
      await courseRef.set({
        'titre': entry.key,
        'majLe': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      for (final lesson in entry.value) {
        final id = lesson['id'] as String;
        final payload = Map<String, dynamic>.from(lesson)..remove('id');
        await courseRef.collection('lessons').doc(id).set(payload);
      }
    }
  }
}
