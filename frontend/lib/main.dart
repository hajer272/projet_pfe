import 'package:flutter/material.dart';
import 'package:projet_pfe/admin/dashboard_screen.dart';
import 'package:projet_pfe/core/theme/app_theme.dart';
import 'package:projet_pfe/views/auth/login.dart';
import 'package:projet_pfe/views/splash/splash_screen.dart';

void main() {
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
      home: DashboardScreen(),
    );
  }
}

