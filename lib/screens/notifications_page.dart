import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/theme_service.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  Future<void> _markAsRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(docId)
        .update({'read': true});
  }

  Future<void> _markAllAsRead(List<QueryDocumentSnapshot> docs) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['read'] != true) {
        batch.update(doc.reference, {'read': true});
      }
    }
    await batch.commit();
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '';
    try {
      final d = (ts as Timestamp).toDate();
      final h = d.hour.toString().padLeft(2, '0');
      final m = d.minute.toString().padLeft(2, '0');
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} à $h:$m';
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
        final en = lang == 'en';

        return Scaffold(
          appBar: AppBar(
            title: Text(en ? 'Notifications' : 'Notifications'),
            backgroundColor: const Color(0xFF005A9C),
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('notifications')
                .where('userId', isEqualTo: user?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.notifications_none,
                          size: 70, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        en
                            ? 'No notifications yet.'
                            : 'Aucune notification pour le moment.',
                        style: const TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              final docs = snapshot.data!.docs.toList();

              // Tri du plus récent au plus ancien
              docs.sort((a, b) {
                final da =
                    (a.data() as Map<String, dynamic>)['date'] as Timestamp?;
                final db =
                    (b.data() as Map<String, dynamic>)['date'] as Timestamp?;
                if (da == null || db == null) return 0;
                return db.compareTo(da);
              });

              final hasUnread = docs.any(
                  (d) => ((d.data() as Map<String, dynamic>)['read'] ?? false) != true);

              return Column(
                children: [
                  if (hasUnread)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.done_all, size: 18),
                            label: Text(
                              en ? 'Mark all as read' : 'Tout marquer comme lu',
                            ),
                            onPressed: () => _markAllAsRead(docs),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final bool read = data['read'] == true;
                        final String type = data['type'] ?? 'info';
                        final String title = data['title'] ?? 'Notification';
                        final String message = data['message'] ?? '';
                        final String dateStr = _formatDate(data['date']);

                        Color color;
                        IconData icon;
                        if (type == 'valide') {
                          color = Colors.green;
                          icon = Icons.check_circle;
                        } else if (type == 'rejete') {
                          color = Colors.red;
                          icon = Icons.cancel;
                        } else {
                          color = const Color(0xFF005A9C);
                          icon = Icons.info;
                        }

                        return Card(
                          elevation: read ? 0 : 2,
                          color: read
                              ? Theme.of(context).cardColor
                              : color.withOpacity(0.08),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Stack(
                              children: [
                                Icon(icon, color: color, size: 32),
                                if (!read)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(
                              title,
                              style: TextStyle(
                                fontWeight:
                                    read ? FontWeight.w500 : FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(message),
                                if (dateStr.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    dateStr,
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ],
                            ),
                            onTap: () {
                              if (!read) _markAsRead(doc.id);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}