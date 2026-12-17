import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';


class AiPage extends StatefulWidget {
  const AiPage({super.key});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // ⚠️ TA CLÉ GEMINI (à régénérer après les tests)
 static const String _apiKey = Secrets.geminiApiKey;
  static const String _model = 'gemini-3.8-flash';

  final List<Map<String, String>> _messages = [
    {
      'role': 'assistant',
      'text':
          'Bonjour ! 👋 Je suis l\'assistant Passion du Dessin. Posez-moi une question sur AutoCAD, SolidWorks, la CAO, la lecture de plans, les QCM ou les exercices.'
    }
  ];

  final List<String> _suggestions = [
    'Extension AutoCAD ?',
    'Comment créer un calque ?',
    'Comment soumettre un exercice ?',
    'Comment marcher un QCM ?',
  ];

  String _lastTopic = '';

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

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({'role': 'assistant', 'text': '⏳ Réflexion en cours...'});
    });
    _controller.clear();
    _scrollToBottom();

    String responseText;
    try {
      responseText = await _askGemini(text);
    } catch (e) {
      responseText =
          '⚠️ Gemini indisponible ($e)\n\nRéponse locale :\n${_getLocalAnswer(text)}';
    }

    if (mounted) {
      setState(() {
        _messages.removeLast();
        _messages.add({'role': 'assistant', 'text': responseText});
      });
      _scrollToBottom();
    }
  }

  Future<String> _askGemini(String question) async {
    if (_apiKey.isEmpty || _apiKey == 'TA_CLE_API_ICI') {
      throw Exception('Clé API manquante');
    }

    const systemPrompt =
        "Tu es l'Assistant de l'application « Passion du Dessin — Le dessin au cœur de l'industrie ». "
        "Tu aides les étudiants en dessin industriel et génie mécanique. "
        "Les cours disponibles sont : AutoCAD Mécanique, SolidWorks - CAO, Conception Mécanique (CAO), Lecture de Plans. "
        "Chaque cours est organisé en 3 niveaux (Débutant, Intermédiaire, Pro) et 3 catégories : Théorie, Exercices pratiques, Évaluation QCM (5 questions, 3/5 pour valider). "
        "Réponds en français, de façon claire, technique et concise. "
        "Utilise si possible des titres courts et des listes à puces. "
        "N'utilise jamais de tableaux Markdown avec des barres |. Utilise des listes à puces à la place. "
        "Si on te demande où trouver quelque chose dans l'application, indique le chemin exact (onglet, cours, niveau).";

    final body = jsonEncode({
      "system_instruction": {
        "parts": [
          {"text": systemPrompt}
        ]
      },
      "contents": [
        {
          "parts": [
            {"text": question}
          ]
        }
      ]
    });

    final models = [
  _model,
  'gemini-3.5-flash-lite',
  'gemini-2.5-flash',
  'gemini-flash-latest',
];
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
            lastError = 'Modèle $m : réponse vide (${response.body})';
          }
        } else {
          lastError = 'Modèle $m → ${response.statusCode} : ${response.body}';
        }
      } catch (e) {
        lastError = 'Modèle $m → $e';
      }
    }

    throw Exception(lastError);
  }

  String _getLocalAnswer(String question) {
    final q = _normalize(question);

    if (q.contains('plus de detail') || q == 'et ensuite' || q == 'ensuite') {
      if (_lastTopic == 'cercle') {
        return 'Pour un cercle : commande CIRCLE (ou C) → clic sur le centre → tape le rayon → Entrée.';
      }
      if (_lastTopic == 'calque') {
        return 'Pour créer un calque : commande LAYER (LA) → bouton « Nouveau » → donne un nom → choisis couleur, type de ligne et épaisseur.';
      }
      if (_lastTopic == 'extension') {
        return 'AutoCAD travaille en .dwg. Pour échanger avec un autre logiciel, exporte en .dxf ou .step.';
      }
      if (_lastTopic == 'exercice') {
        return 'Onglet Exercices → choisis l\'énoncé → « Choisir une image ou un PDF » → « Soumettre mon rendu ».';
      }
      return 'Peux-tu préciser ta question ?';
    }

    if (q.contains('interface') || q.contains('ecran') || q.contains('ruban') || q.contains('ligne de commande')) {
      _lastTopic = 'interface';
      return 'L\'interface d\'AutoCAD comprend : le ruban, la zone de dessin, la ligne de commande en bas, la barre d\'état et le navigateur de vues.';
    }

    if (q.contains('bonjour') || q.contains('salut') || q.contains('hello')) {
      _lastTopic = '';
      return 'Bonjour ! 👋 Pose-moi une question sur AutoCAD, SolidWorks, la CAO, la lecture de plans, les QCM ou les exercices.';
    }

    if (q.contains('extension') || q.contains('format') || q.contains('dwg')) {
      _lastTopic = 'extension';
      if (q.contains('solidworks')) {
        return 'Les formats SolidWorks sont : .sldprt (pièce), .sldasm (assemblage) et .slddrw (mise en plan).';
      }
      return 'Le format natif d\'AutoCAD est .dwg. Le .dxf sert aux échanges entre logiciels.';
    }

    if (q.contains('cercle') || q.contains('circle')) {
      _lastTopic = 'cercle';
      return 'Dans AutoCAD, tape CIRCLE (ou C), clique pour définir le centre, puis saisis le rayon.';
    }

    if (q.contains('calque') || q.contains('layer')) {
      _lastTopic = 'calque';
      return 'Les calques (commande LAYER ou LA) organisent les objets par couleur, type de ligne et épaisseur.';
    }

    if (q.contains('cotation') || q.contains('cote') || q.contains('dim')) {
      _lastTopic = 'cotation';
      return 'Utilise DIM (ou DIMLINEAR, DIMALIGNED, DIMDIAMETER) pour coter ta pièce.';
    }

    if (q.contains('qcm') || q.contains('quiz')) {
      _lastTopic = 'quiz';
      return 'Les QCM sont dans chaque cours (Débutant, Intermédiaire, Pro). 5 questions, 3 bonnes réponses minimum pour valider.';
    }

    if (q.contains('exercice')) {
      _lastTopic = 'exercice';
      return 'Onglet Exercices → choisis un énoncé → envoie une image ou un PDF. Le formateur valide ensuite.';
    }

    if (q.contains('solidworks')) {
      _lastTopic = 'solidworks';
      return 'Dans SolidWorks : Esquisse 2D → contraintes et cotes → Boss-Extrude ou Revolve → Assemblage → Mise en plan.';
    }

    if (q.contains('cao') || q.contains('liaison') || q.contains('pivot')) {
      _lastTopic = 'cao';
      return 'En CAO : pivot = 1 rotation, glissière = 1 translation, rotule = 3 rotations, encastrement = 0 mouvement. Un solide libre a 6 degrés de liberté.';
    }

    return 'Bonne question ! Essaie par exemple : « Comment créer un calque ? », « Quelle est l\'extension d\'AutoCAD ? » ou « Comment soumettre un exercice ? ».';
  }

  // -------- Nettoyage Markdown léger --------
  List<InlineSpan> _buildSpans(String text, TextStyle baseStyle) {
    final cleanedLines = text.split('\n').map((line) {
      var l = line;

      // retire les séparateurs horizontaux
      if (l.trim() == '---' || l.trim() == '***') return '';

      // retire les lignes de séparation de tableau Markdown
      if (l.trim().startsWith('|') && l.contains('---')) return '';

      // titres ### / ## / #
      l = l.replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '');

      // puces : * , - , • -> •
      l = l.replaceFirst(RegExp(r'^\s*[\*\-]\s+'), '• ');

      // retire les backticks
      l = l.replaceAll('`', '');

      // retire les symboles $ (formules LaTeX simples)
      l = l.replaceAll('\$', '');

      // remplace les barres de tableau par des points médians
      l = l.replaceAll('|', ' · ');

      // retire les astérisques d'italique isolés
      l = l.replaceAll(RegExp(r'(?<!\*)\*(?!\*)'), '');

      return l;
    }).join('\n');

    final parts = cleanedLines.split('**');
    final spans = <InlineSpan>[];

    for (var i = 0; i < parts.length; i++) {
      final chunk = parts[i];
      if (chunk.isEmpty) continue;
      spans.add(TextSpan(
        text: chunk,
        style: i.isOdd
            ? baseStyle.copyWith(fontWeight: FontWeight.bold)
            : baseStyle,
      ));
    }
    return spans;
  }

  Widget _formatMessage(String text, {required bool isUser}) {
    final baseStyle = TextStyle(
      color: isUser ? Colors.white : Colors.black87,
      fontSize: 15,
      height: 1.35,
    );

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: _buildSpans(text, baseStyle),
      ),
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
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: const BoxConstraints(maxWidth: 520),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFF005A9C) : Colors.grey[100],
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isUser ? 14 : 2),
                      bottomRight: Radius.circular(isUser ? 2 : 14),
                    ),
                  ),
                  child: _formatMessage(msg['text']!, isUser: isUser),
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
            children: _suggestions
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
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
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
                      hintText: 'Posez votre question...',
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
  }
}