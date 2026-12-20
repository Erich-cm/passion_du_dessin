import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/xp_service.dart';
import '../services/theme_service.dart';

class QuizPage extends StatefulWidget {
  final String quizTitle;
  final String courseId;
  final String lessonId;

  const QuizPage({
    super.key,
    required this.quizTitle,
    required this.courseId,
    required this.lessonId,
  });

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
  List<_QuizQuestion> _questions = [];
  bool _loading = true;
  int _currentIndex = 0;
  int? _selectedIndex;
  int _score = 0;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final snap = await FirebaseFirestore.instance
        .collection('courses')
        .doc(widget.courseId)
        .collection('lessons')
        .doc(widget.lessonId)
        .collection('questions')
        .orderBy('ordre')
        .get();

    final loaded = snap.docs.map((doc) {
      final data = doc.data();
      return _QuizQuestion(
        question: data['question'] ?? '',
        options: List<String>.from(data['options'] ?? []),
        correctIndex: (data['correctIndex'] ?? 0) as int,
      );
    }).toList();

    if (mounted) {
      setState(() {
        _questions = loaded;
        _loading = false;
      });
    }
  }

  void _selectOption(int index) {
    if (_selectedIndex != null) return;
    setState(() => _selectedIndex = index);
  }

  Future<void> _nextQuestion() async {
    final current = _questions[_currentIndex];
    if (_selectedIndex == current.correctIndex) _score++;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
      });
    } else {
      setState(() => _isFinished = true);
      await _saveResult();
    }
  }

  Future<void> _saveResult() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final int seuil = (_questions.length * 0.6).ceil();
      final bool reussi = _score >= seuil;

      await FirebaseFirestore.instance.collection('quiz_results').add({
        'quizTitle': widget.quizTitle,
        'courseId': widget.courseId,
        'lessonId': widget.lessonId,
        'userId': user?.uid,
        'userEmail': user?.email,
        'score': _score,
        'total': _questions.length,
        'reussi': reussi,
        'date': FieldValue.serverTimestamp(),
      });

      int xp = 5;
      if (reussi) xp = (_score == _questions.length) ? 50 : 20;
      await XpService.addXp(xp);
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
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.quizTitle),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _questions.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          en
                              ? 'No questions for this quiz yet.'
                              : 'Aucune question pour ce QCM pour le moment.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _isFinished
                      ? _buildResultScreen(en)
                      : _buildQuestionScreen(en),
        );
      },
    );
  }

  Widget _buildQuestionScreen(bool en) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final question = _questions[_currentIndex];
    final double progress = (_currentIndex + 1) / _questions.length;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            en
                ? 'Question ${_currentIndex + 1} / ${_questions.length}'
                : 'Question ${_currentIndex + 1} / ${_questions.length}',
            style: const TextStyle(
                color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey[200],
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
            final bool answered = _selectedIndex != null;

            Color cardColor = isDark ? Colors.grey[850]! : Colors.white;
            Color borderColor =
                isDark ? Colors.grey.shade700 : Colors.grey.shade300;
            Color textColor = isDark ? Colors.white : Colors.black87;

            if (answered) {
              if (isSelected && isCorrect) {
                cardColor = isDark
                    ? Colors.green.withOpacity(0.25)
                    : Colors.green.shade50;
                borderColor = Colors.green;
                textColor = isDark ? Colors.white : Colors.green[900]!;
              } else if (isSelected && !isCorrect) {
                cardColor =
                    isDark ? Colors.red.withOpacity(0.25) : Colors.red.shade50;
                borderColor = Colors.red;
                textColor = isDark ? Colors.white : Colors.red[900]!;
              } else if (!isSelected && isCorrect) {
                cardColor = isDark
                    ? Colors.green.withOpacity(0.12)
                    : Colors.green.shade50.withOpacity(0.5);
                borderColor =
                    isDark ? Colors.green.shade400 : Colors.green.shade300;
                textColor = isDark ? Colors.white : Colors.green[900]!;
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: textColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          question.options[index],
                          style: TextStyle(fontSize: 16, color: textColor),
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
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              _currentIndex == _questions.length - 1
                  ? (en ? 'See my result' : 'Voir mon résultat')
                  : (en ? 'Next question' : 'Question suivante'),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen(bool en) {
    final int seuil = (_questions.length * 0.6).ceil();
    final bool reussi = _score >= seuil;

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
              reussi
                  ? (en ? 'Congratulations!' : 'Félicitations !')
                  : (en ? 'Almost!' : 'Presque !'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              en
                  ? 'Your score: $_score / ${_questions.length}'
                  : 'Votre score : $_score / ${_questions.length}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              reussi
                  ? (en
                      ? 'You passed this quiz.'
                      : 'Vous avez validé ce QCM.')
                  : (en
                      ? 'At least $seuil correct answers are required. Try again!'
                      : 'Il faut au moins $seuil bonnes réponses pour valider. Réessayez !'),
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
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  en ? 'Back to lessons' : 'Retour aux leçons',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}