import 'package:flutter/material.dart';
import 'package:projet_pfe/core/theme/app_theme.dart';
import 'package:projet_pfe/views/auth/login.dart';
import 'package:projet_pfe/views/splash/splash_screen.dart';
import 'firebase_options.dart';


import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("✅ Firebase initialisé avec succès");
  } catch (e) {
    print("⚠️ Erreur d'initialisation Firebase (Normal sur Web sans options) : $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),//appliquer le thème de l'application
      home: SplashScreen(),
    );
  }
}

