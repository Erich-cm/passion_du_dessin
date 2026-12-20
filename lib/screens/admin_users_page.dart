import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/role_service.dart';
import '../services/theme_service.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  static const _roleColors = {
    'admin': Colors.red,
    'teacher': Colors.orange,
    'student': Colors.blue,
  };

  static const _roleIcons = {
    'admin': Icons.shield,
    'teacher': Icons.school,
    'student': Icons.person,
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: ThemeService.language,
      builder: (context, lang, _) {
        final en = lang == 'en';
        return ValueListenableBuilder<String>(
          valueListenable: RoleService.role,
          builder: (context, role, __) {
            if (role != 'admin') {
              return Scaffold(
                appBar: AppBar(
                  title: Text(en ? 'Access denied' : 'Accès refusé'),
                  backgroundColor: const Color(0xFF005A9C),
                  foregroundColor: Colors.white,
                ),
                body: Center(
                  child: Text(en
                      ? 'Administrators only.'
                      : 'Réservé aux administrateurs.'),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: Text(en ? 'User management' : 'Gestion des utilisateurs'),
                backgroundColor: const Color(0xFF005A9C),
                foregroundColor: Colors.white,
              ),
              body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(child: Text(en ? 'No users.' : 'Aucun utilisateur.'));
                  }

                  final order = {'admin': 0, 'teacher': 1, 'student': 2};
                  final sorted = docs.toList()
                    ..sort((a, b) {
                      final da = a.data();
                      final db = b.data();
                      final oa = order[(da['role'] ?? 'student')] ?? 2;
                      final ob = order[(db['role'] ?? 'student')] ?? 2;
                      if (oa != ob) return oa.compareTo(ob);
                      return (da['email'] ?? '')
                          .toString()
                          .compareTo((db['email'] ?? '').toString());
                    });

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: sorted.length,
                    itemBuilder: (context, i) {
                      final doc = sorted[i];
                      final data = doc.data();
                      final email = (data['email'] ?? '').toString();
                      final nom = (data['nom'] ?? '').toString().trim();
                      final userRole = (data['role'] ?? 'student') as String;
                      final color = _roleColors[userRole] ?? Colors.blue;
                      final icon = _roleIcons[userRole] ?? Icons.person;
                      final isBootstrap = email == RoleService.bootstrapAdminEmail;

                      String roleLabel(String r) {
                        if (en) {
                          if (r == 'admin') return 'Admin';
                          if (r == 'teacher') return 'Teacher';
                          return 'Student';
                        } else {
                          if (r == 'admin') return 'Administrateur';
                          if (r == 'teacher') return 'Formateur';
                          return 'Étudiant';
                        }
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(icon, color: color),
                          ),
                          title: Text(
                            nom.isNotEmpty ? nom : email,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(email),
                          trailing: isBootstrap
                              ? Chip(
                                  label: Text(
                                    en ? 'Admin (fixed)' : 'Admin (fixe)',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  backgroundColor: const Color(0xFFFFCDD2),
                                )
                              : PopupMenuButton<String>(
                                  initialValue: userRole,
                                  onSelected: (newRole) async {
                                    if (newRole != userRole) {
                                      await RoleService.setRole(doc.id, newRole);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                        value: 'student',
                                        child: Text(en ? 'Student' : 'Étudiant')),
                                    PopupMenuItem(
                                        value: 'teacher',
                                        child: Text(en ? 'Teacher' : 'Formateur')),
                                    PopupMenuItem(
                                        value: 'admin',
                                        child: Text(en ? 'Administrator' : 'Administrateur')),
                                  ],
                                  child: Chip(
                                    label: Text(
                                      roleLabel(userRole).toUpperCase(),
                                      style: const TextStyle(
                                          fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    backgroundColor: color.withOpacity(0.2),
                                    deleteIcon: const Icon(Icons.arrow_drop_down),
                                    onDeleted: () {},
                                  ),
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