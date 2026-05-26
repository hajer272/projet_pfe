import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  const OnboardingPage({super.key,
   required this.image,
    required this.title,
    required this.description,});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final responsiveImageHeight = screenSize.height * 0.35; // Maximum 35% de la hauteur de l'écran

    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    image,
                    height: responsiveImageHeight > 280 ? 280 : responsiveImageHeight,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 25),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.Textprimary_color,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        color: AppColors.Textsecondary_color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80), // Espace de sécurité pour laisser respirer les boutons "Passer/Suivant"
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}