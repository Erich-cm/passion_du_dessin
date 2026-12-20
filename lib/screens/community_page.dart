import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../services/theme_service.dart';
import '../services/role_service.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  static const String cloudName = 'h4jkb7ro';
  static const String uploadPreset = 'passion_dessin_preset';

  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  Uint8List? _fileBytes;
  String? _fileName;
  bool _isPdf = false;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      final file = result.files.single;
      setState(() {
        _fileBytes = file.bytes;
        _fileName = file.name;
        _isPdf = file.extension?.toLowerCase() == 'pdf';
      });
    }
  }

  Future<void> _publish() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final title = _titleController.text.trim();
    final message = _messageController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donne un titre à ta publication.')),
      );
      return;
    }
    if (_fileBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis une image ou un PDF.')),
      );
      return;
    }

    setState(() => _isPublishing = true);

    try {
      final uri =
          Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload');
      final req = http.MultipartRequest('POST', uri);
      req.fields['upload_preset'] = uploadPreset;
      req.files.add(http.MultipartFile.fromBytes(
        'file',
        _fileBytes!,
        filename: _fileName ?? 'dessin',
      ));

      final streamed = await req.send();
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode != 200) {
        throw Exception('Envoi échoué (${response.statusCode})');
      }
      final data = jsonDecode(response.body);
      final fileUrl = data['secure_url'] as String;

      String nom = user.email?.split('@').first ?? 'Étudiant';
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        final stored = (userDoc.data()?['nom'] as String?)?.trim();
        if (stored != null && stored.isNotEmpty) nom = stored;
      }

      await FirebaseFirestore.instance.collection('community_posts').add({
        'userId': user.uid,
        'userEmail': user.email,
        'userName': nom,
        'title': title,
        'message': message,
        'fileUrl': fileUrl,
        'fileType': _isPdf ? 'pdf' : 'image',
        'likes': <String>[],
        'date': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _isPublishing = false;
          _titleController.clear();
          _messageController.clear();
          _fileBytes = null;
          _fileName = null;
        });
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Publication partagée avec la communauté !'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPublishing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _toggleLike(String postId, List<String> likes) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final ref =
        FirebaseFirestore.instance.collection('community_posts').doc(postId);
    if (likes.contains(uid)) {
      await ref.update({
        'likes': FieldValue.arrayRemove([uid])
      });
    } else {
      await ref.update({
        'likes': FieldValue.arrayUnion([uid])
      });
    }
  }

  Future<void> _deletePost(String postId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la publication ?'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('community_posts')
          .doc(postId)
          .delete();
    }
  }

  Future<void> _openPdf(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir le PDF.')),
      );
    }
  }

  void _openCreateSheet() {
    _titleController.clear();
    _messageController.clear();
    setState(() {
      _fileBytes = null;
      _fileName = null;
      _isPdf = false;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (context, setSheetState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Nouvelle publication',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      labelText: 'Message (optionnel)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await _pickFile();
                      setSheetState(() {});
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(
                      _fileName == null
                          ? 'Choisir une image ou un PDF'
                          : _fileName!,
                    ),
                  ),
                  if (_fileBytes != null && !_isPdf) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _fileBytes!,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                  if (_isPdf) ...[
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.picture_as_pdf, color: Colors.blueAccent),
                        SizedBox(width: 6),
                        Text('PDF sélectionné'),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _isPublishing ? null : _publish,
                    icon: _isPublishing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send),
                    label: Text(_isPublishing ? 'Publication...' : 'Publier'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005A9C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '';
    try {
      final d = (ts as Timestamp).toDate();
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} à ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        return ValueListenableBuilder<String>(
          valueListenable: RoleService.role,
          builder: (context, role, __) {
            final en = lang == 'en';
            final isTeacher = RoleService.isTeacher;

            return Scaffold(
              appBar: AppBar(
                title: Text(en ? 'Community' : 'Communauté'),
                backgroundColor: const Color(0xFF005A9C),
                foregroundColor: Colors.white,
              ),
              floatingActionButton: FloatingActionButton.extended(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_photo_alternate),
                label: Text(en ? 'Publish' : 'Publier'),
                onPressed: _openCreateSheet,
              ),
              body: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('community_posts')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.groups,
                                size: 80, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              en
                                  ? 'No posts yet. Be the first to share!'
                                  : 'Aucune publication. Sois le premier à partager !',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs.toList()
                    ..sort((a, b) {
                      final da = (a.data()
                          as Map<String, dynamic>)['date'] as Timestamp?;
                      final db = (b.data()
                          as Map<String, dynamic>)['date'] as Timestamp?;
                      if (da == null || db == null) return 0;
                      return db.compareTo(da);
                    });

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final String author = data['userName'] ??
                          data['userEmail']?.split('@').first ??
                          'Étudiant';
                      final String title = data['title'] ?? 'Publication';
                      final String message = data['message'] ?? '';
                      final String fileUrl = data['fileUrl'] ?? '';
                      final String fileType = data['fileType'] ?? 'image';
                      final List<String> likes =
                          List<String>.from(data['likes'] ?? []);
                      final bool liked =
                          user != null && likes.contains(user.uid);
                      final bool canDelete = isTeacher ||
                          (user != null && data['userId'] == user.uid);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFF005A9C),
                                    child: Text(
                                      author.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(author,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                          _formatDate(data['date']),
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (canDelete)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.red),
                                      onPressed: () => _deletePost(doc.id),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(title,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              if (message.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(message),
                              ],
                              const SizedBox(height: 10),
                              if (fileUrl.isNotEmpty && fileType == 'image')
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    fileUrl,
                                    fit: BoxFit.contain,
                                    height: 220,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              if (fileUrl.isNotEmpty && fileType == 'pdf')
                                Row(
                                  children: [
                                    const Icon(Icons.picture_as_pdf,
                                        color: Colors.blueAccent),
                                    const SizedBox(width: 6),
                                    const Expanded(
                                      child: Text(
                                        'Document PDF partagé',
                                        style: TextStyle(
                                            fontStyle: FontStyle.italic),
                                      ),
                                    ),
                                    TextButton.icon(
                                      icon: const Icon(Icons.open_in_new,
                                          size: 16),
                                      label: const Text('Voir'),
                                      onPressed: () =>
                                          _openPdf(context, fileUrl),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      liked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: liked ? Colors.red : Colors.grey,
                                    ),
                                    onPressed: () => _toggleLike(doc.id, likes),
                                  ),
                                  Text('${likes.length}'),
                                ],
                              ),
                              _CommentsSection(postId: doc.id),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// =====================================================
// 💬 Section des commentaires (chat) sous chaque post
// =====================================================
class _CommentsSection extends StatefulWidget {
  final String postId;
  const _CommentsSection({required this.postId});

  @override
  State<_CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<_CommentsSection> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _sending = true);

    try {
      String nom = user.email?.split('@').first ?? 'Étudiant';
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        final stored = (userDoc.data()?['nom'] as String?)?.trim();
        if (stored != null && stored.isNotEmpty) nom = stored;
      }

      await FirebaseFirestore.instance
          .collection('community_posts')
          .doc(widget.postId)
          .collection('comments')
          .add({
        'userId': user.uid,
        'userName': nom,
        'text': text,
        'date': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _controller.clear();
        setState(() => _sending = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '';
    try {
      final d = (ts as Timestamp).toDate();
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return ValueListenableBuilder<String>(
      valueListenable: RoleService.role,
      builder: (context, role, _) {
        final isTeacher = RoleService.isTeacher;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            const SizedBox(height: 4),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('community_posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .orderBy('date')
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Aucun commentaire pour le moment.',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }
                return Column(
                  children: docs.map((d) {
                    final data = d.data() as Map<String, dynamic>;
                    final bool canDelete =
                        isTeacher || (uid != null && data['userId'] == uid);
                    final String nom = data['userName'] ?? 'Étudiant';
                    final String text = data['text'] ?? '';
                    final String dateStr = _formatDate(data['date']);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: const Color(0xFF005A9C),
                            child: Text(
                              nom.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      nom,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                    const SizedBox(width: 6),
                                    if (dateStr.isNotEmpty)
                                      Text(
                                        dateStr,
                                        style: const TextStyle(
                                            fontSize: 11, color: Colors.grey),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(text,
                                    style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                          if (canDelete)
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.delete_outline,
                                  size: 18, color: Colors.red),
                              onPressed: () => d.reference.delete(),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Écrire un commentaire...',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send, color: Color(0xFFFF6B00)),
                  onPressed: _sending ? null : _send,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}