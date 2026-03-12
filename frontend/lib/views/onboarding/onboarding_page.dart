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
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
               image,
               height: 350,
                width: 350),
                SizedBox(height: 20,),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                     Padding(
               padding: const EdgeInsets.symmetric(horizontal: 30),

               child:Text(
                 description,
                 textAlign: TextAlign.center,
                 style: TextStyle(
                   fontSize: 16,
                   fontWeight: FontWeight.normal,
                   color: AppColors.Textsecondary_color
              ),))
                  
                
          ],
        ),
      ),
    );
  }
}