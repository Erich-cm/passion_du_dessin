import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ThemeService {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);
  static final ValueNotifier<String> language = ValueNotifier('fr');

  static Future<void> loadFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        final t = data?['theme'] as String?;
        if (t == 'dark') {
          themeMode.value = ThemeMode.dark;
        } else {
          themeMode.value = ThemeMode.light;
        }
        final l = data?['langue'] as String?;
        if (l != null && l.isNotEmpty) language.value = l;
      }
    } catch (_) {}
  }

  static Future<void> setTheme(bool isDark) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {'theme': isDark ? 'dark' : 'light'},
        SetOptions(merge: true),
      );
    }
  }

  static Future<void> setLanguage(String lang) async {
    language.value = lang;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {'langue': lang},
        SetOptions(merge: true),
      );
    }
  }
}