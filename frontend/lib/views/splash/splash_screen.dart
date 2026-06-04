import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/constants/app_images.dart';
import 'package:projet_pfe/providers/auth_provider.dart';
import 'package:projet_pfe/views/onboarding/onboarding_screen.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/views/doctor/doctor_home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Attendre la fin du rendu puis décider où naviguer
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 3), _navigate);
    });
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    final auth = context.read<AuthProvider>();

    // Attendre que l'AuthProvider finisse son init() si encore en cours
    int waitCount = 0;
    while (mounted &&
        (auth.status == AuthStatus.initial ||
            auth.status == AuthStatus.loading) &&
        waitCount < 30) {
      await Future.delayed(const Duration(milliseconds: 100));
      waitCount++;
    }

    if (!mounted) return;

    if (auth.isAuthenticated && auth.user != null && auth.token != null) {
      // ✅ Session valide → redirection vers le bon dashboard selon le rôle
      final role = auth.user!.userRole?.toLowerCase() ?? '';
      if (role == 'doctor') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorHome(token: auth.token!, user: auth.user!),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Navigation(
              token: auth.token!,
              user: auth.user!,
              profile: auth.profil,
            ),
          ),
        );
      }
    } else {
      // ✅ Pas de session valide → Onboarding
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.background_color, AppColors.secondary],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppImages.logo, height: 250, width: 250),
          ],
        ),
      ),
    );
  }
}