import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/xp_service.dart';

class ExercisePage extends StatefulWidget {
  final String title;
  final String courseId;

  const ExercisePage({super.key, required this.title, required this.courseId});

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  static const String cloudName = 'h4jkb7ro';
  static const String uploadPreset = 'passion_dessin_preset';

  Uint8List? _fileBytes;
  String? _fileName;
  bool _isPdf = false;
  bool _isUploading = false;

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

  Future<void> _submitExercise() async {
    if (_fileBytes == null) return;
    setState(() => _isUploading = true);

    try {
      final uri =
          Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload');
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          _fileBytes!,
          filename: _fileName ?? 'rendu',
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception('Echec envoi (${response.statusCode})');
      }

      final data = jsonDecode(response.body);
      final fileUrl = data['secure_url'] as String;

      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('submissions').add({
        'exerciseTitle': widget.title,
        'courseId': widget.courseId,
        'userId': user?.uid,
        'userEmail': user?.email,
        'fileName': _fileName,
        'fileUrl': fileUrl,
        'type': _isPdf ? 'pdf' : 'image',
        'statut': 'en_attente',
        'date': FieldValue.serverTimestamp(),
      });

      // 🎯 Ajout XP : +10 par soumission
      await XpService.addXp(10);

      if (mounted) {
        setState(() {
          _isUploading = false;
          _fileBytes = null;
          _fileName = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rendu envoye ! +10 XP'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Consigne de l exercice',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choisissez une image ou un PDF de votre dessin, puis soumettez-le pour validation.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _fileBytes == null
                    ? const Center(child: Text('Aucun fichier selectionne'))
                    : _isPdf
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.picture_as_pdf,
                                    size: 80, color: Colors.blueAccent),
                                const SizedBox(height: 10),
                                Text(_fileName ?? 'Document PDF'),
                              ],
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(_fileBytes!, fit: BoxFit.contain),
                          ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickFile,
              icon: const Icon(Icons.upload_file),
              label: const Text('Choisir une image ou un PDF'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed:
                  (_fileBytes == null || _isUploading) ? null : _submitExercise,
              icon: _isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(_isUploading
                  ? 'Envoi en cours...'
                  : 'Soumettre mon rendu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005A9C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}