import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/theme_service.dart';
import 'certificate_page.dart';

class MyCertificatesPage extends StatefulWidget {
  const MyCertificatesPage({super.key});

  @override
  State<MyCertificatesPage> createState() => _MyCertificatesPageState();
}

class _MyCertificatesPageState extends State<MyCertificatesPage> {
  List<Map<String, dynamic>> _coursesData = [];
  bool _loading = true;

  static const Map<String, Map<String, String>> _fallbackTitles = {
    'autocad': {
      'fr': 'AutoCAD Mécanique',
      'en': 'AutoCAD Mechanical',
    },
    'solidworks': {
      'fr': 'SolidWorks - CAO',
      'en': 'SolidWorks - CAD',
    },
    'cao': {
      'fr': 'Conception Mécanique (CAO)',
      'en': 'Mechanical Design (CAD)',
    },
    'lecture_plans': {
      'fr': 'Lecture de Plans',
      'en': 'Blueprint Reading',
    },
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
      final coursesSnap =
          await FirebaseFirestore.instance.collection('courses').get();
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

      // Comptage des exercices validés par cours
      final Map<String, int> validatedExercises = {};
      for (final doc in subsSnap.docs) {
        final cid = doc.data()['courseId'] as String? ?? '';
        validatedExercises[cid] = (validatedExercises[cid] ?? 0) + 1;
      }

      // Comptage des QCM réussis par cours (avec fallback pour anciens QCM sans courseId)
      final Map<String, int> passedQuizzes = {};
      for (final doc in quizzesSnap.docs) {
        var cid = doc.data()['courseId'] as String? ?? '';
        if (cid.isEmpty) {
          final title =
              (doc.data()['quizTitle'] as String? ?? '').toLowerCase();
          if (title.contains('autocad') ||
              title.contains('calques') ||
              title.contains('bases')) {
            cid = 'autocad';
          } else if (title.contains('solidworks') ||
              title.contains('modélisation')) {
            cid = 'solidworks';
          } else if (title.contains('cao') || title.contains('liaisons')) {
            cid = 'cao';
          } else if (title.contains('lecture') || title.contains('coupes')) {
            cid = 'lecture_plans';
          }
        }
        if (cid.isNotEmpty) {
          passedQuizzes[cid] = (passedQuizzes[cid] ?? 0) + 1;
        }
      }

      // Certificats déjà obtenus
      final Map<String, Map<String, dynamic>> certsByCourse = {};
      for (final doc in certsSnap.docs) {
        final cid = doc.data()['courseId'] as String? ?? '';
        certsByCourse[cid] = {'docId': doc.id, ...doc.data()};
      }

      // Construction de la liste des cours avec leurs stats
      final List<Map<String, dynamic>> list = [];
      for (final courseDoc in coursesSnap.docs) {
        final cid = courseDoc.id;
        final titles = _fallbackTitles[cid];
        final titleFr = titles?['fr'] ?? cid;
        final titleEn = titles?['en'] ?? cid;
        final ex = validatedExercises[cid] ?? 0;
        final qz = passedQuizzes[cid] ?? 0;
        list.add({
          'courseId': cid,
          'courseTitleFr': titleFr,
          'courseTitleEn': titleEn,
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

  Future<void> _claimCertificate(Map<String, dynamic> course, bool en) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      String nom = user.email?.split('@').first ?? (en ? 'Student' : 'Étudiant');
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
        'courseTitle': course['courseTitleFr'],
        'code': code,
        'date': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(en
                ? 'Certificate generated successfully!'
                : 'Certificat généré avec succès !'),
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
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';

        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'My certificates' : 'Mes certificats'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _coursesData.isEmpty
                  ? Center(
                      child: Text(
                        en ? 'No courses available.' : 'Aucun cours disponible.',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: _coursesData
                          .map((c) => _courseCard(context, c, en))
                          .toList(),
                    ),
        );
      },
    );
  }

  Widget _courseCard(
      BuildContext context, Map<String, dynamic> course, bool en) {
    final hasCert = course['certificate'] != null;
    final eligible = course['eligible'] == true;
    final int exCount = course['validatedExercises'] as int? ?? 0;
    final int quizCount = course['passedQuizzes'] as int? ?? 0;
    final cardColor = Theme.of(context).cardColor;
    final title = en ? course['courseTitleEn'] : course['courseTitleFr'];

    Color badgeColor = Colors.grey;
    IconData badgeIcon = Icons.lock_outline;
    String badgeText = en ? 'Not eligible' : 'Non éligible';

    if (hasCert) {
      badgeColor = Colors.green;
      badgeIcon = Icons.verified;
      badgeText = en ? 'Certificate obtained' : 'Certificat obtenu';
    } else if (eligible) {
      badgeColor = Colors.orange;
      badgeIcon = Icons.workspace_premium;
      badgeText = en
          ? 'Eligible — you can claim it'
          : 'Éligible — vous pouvez l\'obtenir';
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
                    title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              en
                  ? 'Validated exercises: $exCount'
                  : 'Exercices validés : $exCount',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            Text(
              en ? 'Passed quizzes: $quizCount' : 'QCM réussis : $quizCount',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              badgeText,
              style: TextStyle(
                  color: badgeColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (hasCert)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.visibility),
                  label: Text(
                      en ? 'View certificate' : 'Voir le certificat'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CertificatePage(
                          certificate: course['certificate'],
                        ),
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
                  label: Text(
                      en ? 'Claim my certificate' : 'Obtenir mon certificat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005A9C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => _claimCertificate(course, en),
                ),
              ),
          ],
        ),
      ),
    );
  }
}