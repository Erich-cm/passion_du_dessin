import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'certificate_page.dart';
import '../services/xp_service.dart';

class MyCertificatesPage extends StatefulWidget {
  const MyCertificatesPage({super.key});

  @override
  State<MyCertificatesPage> createState() => _MyCertificatesPageState();
}

class _MyCertificatesPageState extends State<MyCertificatesPage> {
  List<Map<String, dynamic>> _coursesData = [];
  bool _loading = true;

  static const Map<String, String> _fallbackTitles = {
    'autocad': 'AutoCAD Mécanique',
    'solidworks': 'SolidWorks - CAO',
    'cao': 'Conception Mécanique (CAO)',
    'lecture_plans': 'Lecture de Plans',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _loading = true);

    try {
      final coursesSnap = await FirebaseFirestore.instance.collection('courses').get();
      final subsSnap = await FirebaseFirestore.instance
          .collection('submissions')
          .where('userId', isEqualTo: user.uid)
          .where('statut', isEqualTo: 'valide')
          .get();
      final quizzesSnap = await FirebaseFirestore.instance
          .collection('quiz_results')
          .where('userId', isEqualTo: user.uid)
          .where('reussi', isEqualTo: true)
          .get();
      final certsSnap = await FirebaseFirestore.instance
          .collection('certificates')
          .where('userId', isEqualTo: user.uid)
          .get();

      final Map<String, int> validatedExercises = {};
      for (final doc in subsSnap.docs) {
        final cid = doc.data()['courseId'] as String? ?? '';
        validatedExercises[cid] = (validatedExercises[cid] ?? 0) + 1;
      }

      final Map<String, int> passedQuizzes = {};
      for (final doc in quizzesSnap.docs) {
        final cid = doc.data()['courseId'] as String? ?? '';
        passedQuizzes[cid] = (passedQuizzes[cid] ?? 0) + 1;
      }

      final Map<String, Map<String, dynamic>> certsByCourse = {};
      for (final doc in certsSnap.docs) {
        final cid = doc.data()['courseId'] as String? ?? '';
        certsByCourse[cid] = {'docId': doc.id, ...doc.data()};
      }

      final List<Map<String, dynamic>> list = [];
      for (final courseDoc in coursesSnap.docs) {
        final cid = courseDoc.id;
        final title = _fallbackTitles[cid] ?? cid;
        final ex = validatedExercises[cid] ?? 0;
        final qz = passedQuizzes[cid] ?? 0;
        list.add({
          'courseId': cid,
          'courseTitle': title,
          'validatedExercises': ex,
          'passedQuizzes': qz,
          'eligible': ex >= 1 && qz >= 1,
          'certificate': certsByCourse[cid],
        });
      }

      if (mounted) {
        setState(() {
          _coursesData = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _claimCertificate(Map<String, dynamic> course) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      String nom = user.email?.split('@').first ?? 'Étudiant';
      if (userDoc.exists) {
        final n = (userDoc.data()?['nom'] as String?)?.trim();
        if (n != null && n.isNotEmpty) nom = n;
      }

      final now = DateTime.now();
      final code =
          'PDD-${now.millisecondsSinceEpoch.toRadixString(36).toUpperCase()}-${user.uid.substring(0, 4).toUpperCase()}';

      await FirebaseFirestore.instance.collection('certificates').add({
        'userId': user.uid,
        'userEmail': user.email,
        'userName': nom,
        'courseId': course['courseId'],
        'courseTitle': course['courseTitle'],
        'code': code,
        'date': FieldValue.serverTimestamp(),
      });
            await XpService.addXp(100);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Certificat généré avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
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
        title: const Text('Mes certificats'),
        backgroundColor: const Color(0xFF005A9C),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _coursesData.isEmpty
              ? const Center(child: Text('Aucun cours disponible.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: _coursesData.map(_buildCourseCard).toList(),
                ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course) {
    final bool hasCert = course['certificate'] != null;
    final bool eligible = course['eligible'] == true;
    final int exCount = course['validatedExercises'] as int? ?? 0;
    final int quizCount = course['passedQuizzes'] as int? ?? 0;
    final cardColor = Theme.of(context).cardColor;

    Color badgeColor = Colors.grey;
    IconData badgeIcon = Icons.lock_outline;
    String badgeText = 'Non éligible';

    if (hasCert) {
      badgeColor = Colors.green;
      badgeIcon = Icons.verified;
      badgeText = 'Certificat obtenu';
    } else if (eligible) {
      badgeColor = Colors.orange;
      badgeIcon = Icons.workspace_premium;
      badgeText = 'Éligible — vous pouvez l\'obtenir';
    }

    return Card(
      elevation: 2,
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(badgeIcon, color: badgeColor, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    course['courseTitle'],
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Exercices validés : $exCount',
                style: const TextStyle(fontSize: 13, color: Colors.grey)),
            Text('QCM réussis : $quizCount',
                style: const TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(badgeText,
                style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (hasCert)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.visibility),
                  label: const Text('Voir le certificat'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CertificatePage(certificate: course['certificate']),
                      ),
                    );
                  },
                ),
              )
            else if (eligible)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.workspace_premium),
                  label: const Text('Obtenir mon certificat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005A9C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => _claimCertificate(course),
                ),
              ),
          ],
        ),
      ),
    );
  }
}