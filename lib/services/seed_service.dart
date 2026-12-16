import 'package:cloud_firestore/cloud_firestore.dart';

class SeedService {
  static Future<void> seedAllCourses() async {
    final db = FirebaseFirestore.instance;

    final Map<String, List<Map<String, dynamic>>> lessonsData = {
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

    for (final entry in lessonsData.entries) {
      final courseRef = db.collection('courses').doc(entry.key);
      await courseRef.set({
        'titre': entry.key,
        'majLe': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      for (final lesson in entry.value) {
        final id = lesson['id'] as String;
        final payload = Map<String, dynamic>.from(lesson)..remove('id');
        await courseRef.collection('lessons').doc(id).set(payload, SetOptions(merge: true));
      }
    }

    final Map<String, Map<String, List<Map<String, dynamic>>>> quizData = {
      'autocad': {
        'auto_4': [
          {'ordre': 1, 'question': 'Quel est le format de fichier natif d\'AutoCAD ?', 'options': ['.pdf', '.dwg', '.jpg', '.docx'], 'correctIndex': 1},
          {'ordre': 2, 'question': 'Quelle commande trace une ligne ?', 'options': ['LINE (L)', 'CIRCLE (C)', 'ERASE (E)', 'ZOOM (Z)'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Quelle commande crée un cercle ?', 'options': ['ARC', 'CIRCLE (C)', 'RECTANGLE', 'SPLINE'], 'correctIndex': 1},
          {'ordre': 4, 'question': 'À quoi sert la touche F8 ?', 'options': ['Menu Fichier', 'Mode Ortho (angle droit)', 'Supprimer', 'Changer couleur'], 'correctIndex': 1},
          {'ordre': 5, 'question': 'Commande pour enregistrer rapidement ?', 'options': ['SAVEAS', 'QSAVE (Ctrl+S)', 'EXPORT', 'PRINT'], 'correctIndex': 1},
        ],
        'auto_8': [
          {'ordre': 1, 'question': 'À quoi sert un calque (layer) dans AutoCAD ?', 'options': ['À organiser les objets par type', 'À imprimer', 'À supprimer le dessin', 'À changer de fichier'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Que permet de définir le type de ligne ?', 'options': ['La couleur', 'Le motif (continu, tirets, axes)', 'L\'épaisseur', 'La vitesse'], 'correctIndex': 1},
          {'ordre': 3, 'question': 'Une tolérance dimensionnelle indique :', 'options': ['La marge admissible autour de la cote nominale', 'La couleur de la pièce', 'Le prix de revient', 'La matière'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Pour coter une pièce, on utilise la commande :', 'options': ['DIM', 'MOVE', 'COPY', 'ROTATE'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Quelle commande permet de hachurer une section ?', 'options': ['HATCH', 'LINE', 'TRIM', 'EXTEND'], 'correctIndex': 0},
        ],
        'auto_12': [
          {'ordre': 1, 'question': 'Un bloc (block) dans AutoCAD sert à :', 'options': ['Regrouper des objets réutilisables', 'Changer le fond', 'Exporter en PDF', 'Mesurer le temps'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'La commande XREF sert à :', 'options': ['Lier un dessin externe', 'Supprimer un calque', 'Créer un cercle', 'Coter un angle'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Un assemblage réunit :', 'options': ['Plusieurs pièces avec des contraintes', 'Une seule ligne', 'Des textes', 'Des calques'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'La norme ISO définit notamment :', 'options': ['Les tolérances et symboles normalisés', 'Les couleurs d\'écran', 'La taille du cartouche uniquement', 'Les polices'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Pour imprimer à l\'échelle 1:2, on configure :', 'options': ['La mise en page (Layout)', 'La couleur', 'Le calque 0', 'Le mode Ortho'], 'correctIndex': 0},
        ],
      },
      'solidworks': {
        'sw_4': [
          {'ordre': 1, 'question': 'Quelle est l\'extension native des pièces SolidWorks ?', 'options': ['.dwg', '.sldprt', '.step', '.pdf'], 'correctIndex': 1},
          {'ordre': 2, 'question': 'Quel module permet de créer une pièce 3D ?', 'options': ['Part (Pièce)', 'Drawing', 'Assembly', 'Simulation'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Que faut-il ajouter à une esquisse pour la rendre complètement définie ?', 'options': ['Des couleurs', 'Des contraintes et cotes', 'Des calques', 'Des vues'], 'correctIndex': 1},
          {'ordre': 4, 'question': 'Quelle fonction crée un volume par ajout de matière le long d\'un profil ?', 'options': ['Extrusion (Boss-Extrude)', 'Esquisse', 'Congé', 'Perçage'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Quel type de fichier regroupe plusieurs pièces SolidWorks ?', 'options': ['.slddrw', '.sldasm', '.sldprt', '.dxf'], 'correctIndex': 1},
        ],
        'sw_8': [
          {'ordre': 1, 'question': 'Une révolution (Revolve) s\'obtient par :', 'options': ['Rotation d\'un profil autour d\'un axe', 'Extrusion droite', 'Perçage', 'Miroir'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Dans un assemblage, les pièces sont positionnées par :', 'options': ['Des contraintes (mates)', 'Des couleurs', 'Des calques', 'Des dessins'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Un plan de référence (Reference Plane) sert à :', 'options': ['Définir une esquisse ou un axe', 'Imprimer', 'Nommer la pièce', 'Changer le matériau'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Le congé (Fillet) arrondit :', 'options': ['Une arête ou un coin', 'Un plan', 'Une vue', 'Un texte'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Une répétition linéaire (Linear Pattern) permet :', 'options': ['De dupliquer une fonction régulièrement', 'De supprimer une pièce', 'De coter', 'D\'imprimer'], 'correctIndex': 0},
        ],
        'sw_11': [
          {'ordre': 1, 'question': 'Une nomenclature (BOM) liste :', 'options': ['Les composants et quantités d\'un assemblage', 'Les couleurs', 'Les plans uniquement', 'Les prix'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'La mise en plan (Drawing) sert à :', 'options': ['Générer les vues 2D cotées de la pièce', 'Créer un volume', 'Simuler', 'Imprimer directement'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Le tolérancement géométrique (GD&T) définit :', 'options': ['Forme, orientation, position admissibles', 'La matière', 'Le prix', 'La vitesse'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Une configuration permet :', 'options': ['Plusieurs variantes d\'une même pièce', 'Un seul fichier PDF', 'La suppression', 'Le changement de langue'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Pour exporter en STEP, on utilise :', 'options': ['File > Save As > STEP', 'Print', 'Rebuild', 'Sketch'], 'correctIndex': 0},
        ],
      },
      'cao': {
        'cao_4': [
          {'ordre': 1, 'question': 'En CAO, que représente une liaison encastrement ?', 'options': ['0 degré de liberté', '3 degrés de liberté', '6 degrés de liberté', '1 degré de liberté'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Que signifie CAO ?', 'options': ['Conception Assistée par Ordinateur', 'Calcul Automatique Optimisé', 'Construction Aérospatiale Organisée', 'Commande Automatique Outillée'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Une chaîne de cotes sert à :', 'options': ['Choisir la couleur', 'Garantir un jeu fonctionnel', 'Imprimer le plan', 'Réduire le poids'], 'correctIndex': 1},
          {'ordre': 4, 'question': 'Le tolérancement géométrique définit :', 'options': ['La forme et la position admissibles', 'La matière de la pièce', 'Le prix', 'La vitesse de production'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Le maillon terminating d\'une chaîne de cotes est :', 'options': ['La cote condition', 'La cote nominale', 'L\'échelle', 'Le cartouche'], 'correctIndex': 0},
        ],
        'cao_7': [
          {'ordre': 1, 'question': 'Une liaison pivot autorise :', 'options': ['1 rotation', '1 translation', '2 rotations', '0 mouvement'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Une liaison glissière autorise :', 'options': ['1 translation', '1 rotation', '3 translations', '2 rotations'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Une liaison rotule (sphérique) autorise :', 'options': ['3 rotations', '1 translation', '2 translations', '0 rotation'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Un arbre de transmission est généralement modélisé par :', 'options': ['Un cylindre avec épaulements', 'Une sphère', 'Un cône uniquement', 'Un plan'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Le nombre de degrés de liberté d\'un solide libre dans l\'espace est :', 'options': ['6', '3', '2', '1'], 'correctIndex': 0},
        ],
        'cao_10': [
          {'ordre': 1, 'question': 'Un réducteur épicycloïdal comprend :', 'options': ['Planétaire, satellites et porte-satellites', 'Un seul engrenage', 'Deux poulies', 'Une courroie'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'L\'optimisation en conception vise à :', 'options': ['Réduire masse/coût en gardant la résistance', 'Changer la couleur', 'Supprimer les plans', 'Augmenter le prix'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Le tolérancement dimensionnel sert à :', 'options': ['Définir les limites admissibles', 'Choisir la matière', 'Imprimer', 'Coter la couleur'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Un ajustement H7/g6 est un ajustement :', 'options': ['Avec jeu', 'Serré', 'Incertain', 'Fileté'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'La gamme de fabrication décrit :', 'options': ['Les étapes d\'usinage de la pièce', 'Le prix du marché', 'Le logo', 'Le logiciel utilisé'], 'correctIndex': 0},
        ],
      },
      'lecture_plans': {
        'lp_4': [
          {'ordre': 1, 'question': 'Combien de vues principales utilise-t-on généralement en projection européenne ?', 'options': ['2', '3', '4', '6'], 'correctIndex': 1},
          {'ordre': 2, 'question': 'Que représente un trait continu fin sur un plan ?', 'options': ['Une arête cachée', 'Une ligne de cote ou d\'attache', 'Un axe de symétrie', 'Un plan de coupe'], 'correctIndex': 1},
          {'ordre': 3, 'question': 'Un trait mixte fin long et court représente :', 'options': ['Un axe de révolution ou de symétrie', 'Une arête visible', 'Une arête cachée', 'Une surface rugueuse'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Le cartouche d\'un plan contient :', 'options': ['Le nom et les infos de la pièce', 'Les dimensions uniquement', 'La note de calcul', 'Le programme d\'usinage'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'La section A-A indique :', 'options': ['Une coupe ou section de la pièce', 'Une vue de dessus', 'L\'échelle du plan', 'Le matériau utilisé'], 'correctIndex': 0},
        ],
        'lp_7': [
          {'ordre': 1, 'question': 'Le hachurage dans une coupe indique :', 'options': ['La matière coupée', 'Le vide', 'Un axe', 'Une cote'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Une demi-coupe est utilisée pour :', 'options': ['Les pièces symétriques', 'Les pièces rondes uniquement', 'Les plans de bâtiment', 'Les pièces trop petites'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Une coupe brisée à plans parallèles sert à :', 'options': ['Montrer des détails décalés sur un même plan', 'Cacher des arêtes', 'Agrandir le cartouche', 'Diminuer l\'échelle'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Sur un plan d\'ensemble, la nomenclature est :', 'options': ['La liste des pièces repérées', 'La couleur', 'L\'échelle', 'Le logo'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'Une vue de détail (ex : D) sert à :', 'options': ['Agrandir une zone précise', 'Montrer la pièce entière', 'Coter la matière', 'Donner le prix'], 'correctIndex': 0},
        ],
        'lp_10': [
          {'ordre': 1, 'question': 'Les tolérances géométriques ISO utilisent :', 'options': ['Des symboles normalisés (perpendicularité, planéité...)', 'Des couleurs uniquement', 'Des lettres sans symboles', 'Des notes orales'], 'correctIndex': 0},
          {'ordre': 2, 'question': 'Une référence (datum) sert à :', 'options': ['Définir une origine de mesure', 'Colorier le plan', 'Imprimer', 'Coter la rugosité'], 'correctIndex': 0},
          {'ordre': 3, 'question': 'Le symbole de rugosité indique :', 'options': ['L\'état de surface admissible', 'La couleur', 'Le matériau', 'La masse'], 'correctIndex': 0},
          {'ordre': 4, 'question': 'Un plan complet normalisé doit contenir :', 'options': ['Vues, cotes, tolérances, cartouche et nomenclature', 'Uniquement les vues', 'Seulement le cartouche', 'Uniquement le titre'], 'correctIndex': 0},
          {'ordre': 5, 'question': 'La projection européenne (premier dioptre) place la vue de droite :', 'options': ['À gauche de la vue de face', 'À droite', 'Au-dessus', 'En dessous'], 'correctIndex': 0},
        ],
      },
    };

    for (final courseEntry in quizData.entries) {
      final courseId = courseEntry.key;
      for (final lessonEntry in courseEntry.value.entries) {
        final lessonId = lessonEntry.key;
        final questions = lessonEntry.value;
        final qRef = db
            .collection('courses')
            .doc(courseId)
            .collection('lessons')
            .doc(lessonId)
            .collection('questions');

        for (var i = 0; i < questions.length; i++) {
          await qRef.doc('q_${i + 1}').set(questions[i]);
        }
      }
    }
  }
}
