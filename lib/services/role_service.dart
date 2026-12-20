import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoleService {
  /// Email toujours admin (bootstrap).
  static const String bootstrapAdminEmail = 'erichnegou@gmail.com';

  /// Rôle courant : 'student' | 'teacher' | 'admin'
  static final ValueNotifier<String> role = ValueNotifier<String>('student');

  static StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  static bool get isTeacher => role.value == 'teacher' || role.value == 'admin';
  static bool get isAdmin => role.value == 'admin';

  /// Charge le rôle depuis Firestore. À appeler au login et au splash.
  static Future<void> load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      role.value = 'student';
      return;
    }

    // Bootstrap admin : toujours admin, on persiste le rôle si besoin
    if (user.email == bootstrapAdminEmail) {
      role.value = 'admin';
      try {
        final ref =
            FirebaseFirestore.instance.collection('users').doc(user.uid);
        final doc = await ref.get();
        if (!doc.exists || doc.data()?['role'] != 'admin') {
          await ref.set({'role': 'admin'}, SetOptions(merge: true));
        }
      } catch (_) {}
      return;
    }

    // Autres utilisateurs : lecture du rôle dans users/{uid}
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      role.value = (doc.data()?['role'] as String?) ?? 'student';
    } catch (_) {
      role.value = 'student';
    }
  }

  /// Écoute les changements de rôle en temps réel (admin qui promeut/rétrograde).
  static void startListening() {
    _sub?.cancel();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      role.value = 'student';
      return;
    }
    if (user.email == bootstrapAdminEmail) {
      role.value = 'admin';
      return;
    }
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
      if (doc.exists) {
        role.value = (doc.data()?['role'] as String?) ?? 'student';
      }
    });
  }

  /// Charge + démarre l'écoute. À appeler après login ou dans le splash.
  static Future<void> initialize() async {
    await load();
    startListening();
  }

  /// Stoppe l'écoute (au logout).
  static void stopListening() {
    _sub?.cancel();
    _sub = null;
    role.value = 'student';
  }

  /// Change le rôle d'un utilisateur (admin uniquement).
  static Future<void> setRole(String uid, String newRole) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({'role': newRole}, SetOptions(merge: true));
  }
}