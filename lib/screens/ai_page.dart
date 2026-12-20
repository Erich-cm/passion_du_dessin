import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';
import '../services/theme_service.dart';

class AiPage extends StatefulWidget {
  const AiPage({super.key});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const String _apiKey = Secrets.geminiApiKey;
  static const String _model = 'gemini-3.8-flash';

  List<Map<String, String>> _messages = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final en = ThemeService.language.value == 'en';
      _messages = [
        {
          'role': 'assistant',
          'text': en
              ? 'Hello! 👋 I am the Passion du Dessin assistant. Ask me anything about AutoCAD, SolidWorks, CAD, blueprint reading, quizzes or exercises.'
              : 'Bonjour ! 👋 Je suis l\'assistant Passion du Dessin. Posez-moi une question sur AutoCAD, SolidWorks, la CAO, la lecture de plans, les QCM ou les exercices.'
        }
      ];
      _initialized = true;
    }
  }

  String _normalize(String s) {
    s = s.toLowerCase();
    s = s.replaceAll('é', 'e').replaceAll('è', 'e').replaceAll('ê', 'e');
    s = s.replaceAll('à', 'a').replaceAll('â', 'a');
    s = s.replaceAll('î', 'i').replaceAll('ï', 'i');
    s = s.replaceAll('ô', 'o').replaceAll('ö', 'o');
    s = s.replaceAll('ù', 'u').replaceAll('û', 'u').replaceAll('ü', 'u');
    s = s.replaceAll('ç', 'c');
    s = s.replaceAll('extention', 'extension');
    s = s.replaceAll('autocade', 'autocad');
    s = s.replaceAll('solidwork', 'solidworks');
    return s.trim();
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    final en = ThemeService.language.value == 'en';

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({
        'role': 'assistant',
        'text': en ? '⏳ Thinking...' : '⏳ Réflexion en cours...'
      });
    });
    _controller.clear();
    _scrollToBottom();

    String responseText;
    try {
      responseText = await _askGemini(text, en);
    } catch (e) {
      responseText = en
          ? '⚠️ Gemini unavailable ($e)\n\nLocal answer:\n${_getLocalAnswer(text, en)}'
          : '⚠️ Gemini indisponible ($e)\n\nRéponse locale :\n${_getLocalAnswer(text, en)}';
    }

    if (mounted) {
      setState(() {
        _messages.removeLast();
        _messages.add({'role': 'assistant', 'text': responseText});
      });
      _scrollToBottom();
    }
  }

  Future<String> _askGemini(String question, bool en) async {
    if (_apiKey.isEmpty || _apiKey == 'TA_CLE_API_ICI') {
      throw Exception('Clé API manquante');
    }

    final systemPrompt = en
        ? "You are the Assistant of the « Passion du Dessin — Drawing at the heart of industry » application. "
            "You help students in industrial drawing and mechanical engineering. "
            "Available courses: AutoCAD Mechanical, SolidWorks - CAD, Mechanical Design (CAD), Blueprint Reading. "
            "Each course is organized in 3 levels (Beginner, Intermediate, Pro) and 3 categories: Theory, Practical exercises, Quiz (5 questions, 3/5 to pass). "
            "Answer in English, clearly, technically and concisely. "
            "Use short headings and bullet lists when possible. "
            "Never use Markdown tables with |. Use bullet lists instead. "
            "If asked where to find something in the app, give the exact path (tab, course, level)."
        : "Tu es l'Assistant de l'application « Passion du Dessin — Le dessin au cœur de l'industrie ». "
            "Tu aides les étudiants en dessin industriel et génie mécanique. "
            "Les cours disponibles sont : AutoCAD Mécanique, SolidWorks - CAO, Conception Mécanique (CAO), Lecture de Plans. "
            "Chaque cours est organisé en 3 niveaux (Débutant, Intermédiaire, Pro) et 3 catégories : Théorie, Exercices pratiques, Évaluation QCM (5 questions, 3/5 pour valider). "
            "Réponds en français, de façon claire, technique et concise. "
            "Utilise si possible des titres courts et des listes à puces. "
            "N'utilise jamais de tableaux Markdown avec des barres |. Utilise des listes à puces à la place. "
            "Si on te demande où trouver quelque chose dans l'application, indique le chemin exact (onglet, cours, niveau).";

    final body = jsonEncode({
      "system_instruction": {
        "parts": [{"text": systemPrompt}]
      },
      "contents": [
        {
          "parts": [{"text": question}]
        }
      ]
    });

    final models = [_model, 'gemini-3.8-flash', 'gemini-2.5-flash', 'gemini-flash-latest'];
    String lastError = '';

    for (final m in models) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$m:generateContent',
        );
        final response = await http
            .post(
              url,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': _apiKey,
              },
              body: body,
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            return candidates[0]['content']['parts'][0]['text'] as String;
          } else {
            lastError = 'Model $m : empty response (${response.body})';
          }
        } else {
          lastError = 'Model $m → ${response.statusCode} : ${response.body}';
        }
      } catch (e) {
        lastError = 'Model $m → $e';
      }
    }
    throw Exception(lastError);
  }

  String _getLocalAnswer(String question, bool en) {
    final q = _normalize(question);
    if (q.contains('extension') || q.contains('format') || q.contains('dwg')) {
      return en
          ? 'AutoCAD native format is .dwg.'
          : 'Le format natif d\'AutoCAD est .dwg.';
    }
    if (q.contains('cercle') || q.contains('circle')) {
      return en
          ? 'In AutoCAD, type CIRCLE (or C), click the center, then enter the radius.'
          : 'Dans AutoCAD, tape CIRCLE (ou C), clique pour le centre, puis saisis le rayon.';
    }
    if (q.contains('calque') || q.contains('layer')) {
      return en
          ? 'Layers (LAYER) organize objects by color, linetype and lineweight.'
          : 'Les calques (LAYER) organisent les objets par couleur, type de ligne et épaisseur.';
    }
    if (q.contains('qcm') || q.contains('quiz')) {
      return en
          ? 'Quizzes are in each course (5 questions, 3/5 to pass).'
          : 'Les QCM sont dans chaque cours (5 questions, 3/5 pour valider).';
    }
    if (q.contains('exercice') || q.contains('exercise')) {
      return en
          ? 'Exercises tab → choose an exercise → send an image or PDF.'
          : 'Onglet Exercices → choisis un énoncé → envoie une image ou un PDF.';
    }
    return en
        ? 'Good question! Try: "How to create a layer?" or "AutoCAD extension?".'
        : 'Bonne question ! Essaie : « Comment créer un calque ? » ou « Extension AutoCAD ? ».';
  }

  List<InlineSpan> _buildSpans(String text, TextStyle baseStyle) {
    final cleanedLines = text.split('\n').map((line) {
      var l = line;
      if (l.trim() == '---' || l.trim() == '***') return '';
      if (l.trim().startsWith('|') && l.contains('---')) return '';
      l = l.replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '');
      l = l.replaceFirst(RegExp(r'^\s*[\*\-]\s+'), '• ');
      l = l.replaceAll('`', '');
      l = l.replaceAll('\$', '');
      l = l.replaceAll('|', ' · ');
      l = l.replaceAll(RegExp(r'(?<!\*)\*(?!\*)'), '');
      return l;
    }).join('\n');

    final parts = cleanedLines.split('**');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(TextSpan(
        text: parts[i],
        style: i.isOdd
            ? baseStyle.copyWith(fontWeight: FontWeight.bold)
            : baseStyle,
      ));
    }
    return spans;
  }

  Widget _formatMessage(String text, {required bool isUser, required bool isDark}) {
    final baseStyle = TextStyle(
      color: isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
      fontSize: 15,
      height: 1.35,
    );
    return RichText(
      text: TextSpan(style: baseStyle, children: _buildSpans(text, baseStyle)),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardColor = Theme.of(context).cardColor;
        final assistantBubble = isDark ? Colors.grey[800] : Colors.grey[100];

        final suggestions = [
          en ? 'AutoCAD extension?' : 'Extension AutoCAD ?',
          en ? 'How to create a layer?' : 'Comment créer un calque ?',
          en ? 'How to submit an exercise?' : 'Comment soumettre un exercice ?',
          en ? 'How do quizzes work?' : 'Comment marcher un QCM ?',
        ];

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: const BoxConstraints(maxWidth: 520),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF005A9C) : assistantBubble,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(14),
                          topRight: const Radius.circular(14),
                          bottomLeft: Radius.circular(isUser ? 14 : 2),
                          bottomRight: Radius.circular(isUser ? 2 : 14),
                        ),
                      ),
                      child: _formatMessage(msg['text']!,
                          isUser: isUser, isDark: isDark),
                    ),
                  );
                },
              ),
            ),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: suggestions
                    .map((s) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(s, style: const TextStyle(fontSize: 12)),
                            onPressed: () => _sendMessage(s),
                          ),
                        ))
                    .toList(),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              decoration: BoxDecoration(
                color: cardColor,
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: en ? 'Ask your question...' : 'Posez votre question...',
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: const Color(0xFFFF6B00),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white, size: 20),
                        onPressed: () => _sendMessage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}