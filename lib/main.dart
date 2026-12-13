import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';

void main() async {
  // 1. On s'assure que Flutter est prêt
  WidgetsFlutterBinding.ensureInitialized();

  // 2. On allume Firebase avec tes clés
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. On lance l'application
  runApp(const PassionDuDessinApp());
}