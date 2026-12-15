import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizPage extends StatefulWidget {
  final String quizTitle;

  const QuizPage({super.key, required this.quizTitle});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const _QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class _QuizPageState extends State<QuizPage> {
  final List<_QuizQuestion> _questions = const [
    _QuizQuestion(
      question: "Quel est le format de fichier natif d'AutoCAD ?",
      options: [".pdf", ".dwg", ".jpg", ".docx"],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: "Quelle commande permet de tracer une ligne dans AutoCAD ?",
      options: ["LINE (L)", "CIRCLE (C)", "ERASE (E)", "ZOOM (Z)"],
      correctIndex: 0,
    ),
    _QuizQuestion(
      question: "Quelle est la commande principale pour créer un cercle ?",
      options: ["ARC", "CIRCLE (C)", "RECTANGLE (REC)", "SPLINE"],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: "À quoi sert la touche F8 dans AutoCAD ?",
      options: [
        "Ouvrir le menu Fichier",
        "Activer/Désactiver le mode Ortho (angle droit)",
        "Supprimer le dernier objet",
        "Changer la couleur",
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: "Quelle commande permet d'enregistrer rapidement votre dessin ?",
      options: ["SAVEAS", "QSAVE (ou Ctrl+S)", "EXPORT", "PRINT"],
      correctIndex: 1,
    ),
  ];

  int _currentIndex = 0;
  int? _selectedIndex;
  int _score = 0;
  bool _isFinished = false;

  void _selectOption(int index) {
    if (_selectedIndex != null) return; // Empêche de changer après avoir répondu
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _nextQuestion() async {
    final current = _questions[_currentIndex];

    if (_selectedIndex == current.correctIndex) {
      _score++;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
      });
    } else {
      // Fin du QCM : afficher le résultat et sauvegarder
      setState(() {
        _isFinished = true;
      });
      await _saveResult();
    }
  }

  Future<void> _saveResult() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('quiz_results').add({
        'quizTitle': widget.quizTitle,
        'userId': user?.uid,
        'userEmail': user?.email,
        'score': _score,
        'total': _questions.length,
        'reussi': _score >= 3,
        'date': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Résultat non sauvegardé : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: _isFinished ? _buildResultScreen() : _buildQuestionScreen(),
    );
  }

  Widget _buildQuestionScreen() {
    final question = _questions[_currentIndex];
    final double progress = (_currentIndex + 1) / _questions.length;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Question ${_currentIndex + 1} / ${_questions.length}',
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            color: const Color(0xFFFF6B00),
            minHeight: 6,
          ),
          const SizedBox(height: 24),
          Text(
            question.question,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          ...List.generate(question.options.length, (index) {
            final bool isSelected = _selectedIndex == index;
            final bool isCorrect = index == question.correctIndex;

            Color cardColor = Colors.white;
            Color borderColor = Colors.grey.shade300;

            if (_selectedIndex != null) {
              if (isSelected && isCorrect) {
                cardColor = Colors.green.shade50;
                borderColor = Colors.green;
              } else if (isSelected && !isCorrect) {
                cardColor = Colors.red.shade50;
                borderColor = Colors.red;
              } else if (!isSelected && isCorrect) {
                // Montrer aussi la bonne réponse après sélection
                cardColor = Colors.green.shade50.withOpacity(0.5);
                borderColor = Colors.green.shade300;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () => _selectOption(index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border.all(color: borderColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${String.fromCharCode(65 + index)}. ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          question.options[index],
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          isCorrect ? Icons.check_circle : Icons.cancel,
                          color: isCorrect ? Colors.green : Colors.red,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          ElevatedButton(
            onPressed: _selectedIndex == null ? null : _nextQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005A9C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _currentIndex == _questions.length - 1
                  ? 'Voir mon résultat'
                  : 'Question suivante',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    final bool reussi = _score >= 3;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              reussi ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 90,
              color: reussi ? Colors.orange : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              reussi ? 'Félicitations !' : 'Presque !',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Votre score : $_score / ${_questions.length}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              reussi
                  ? 'Vous avez validé ce QCM.'
                  : 'Il faut au moins 3 bonnes réponses pour valider. Réessayez !',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005A9C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retour aux leçons', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
