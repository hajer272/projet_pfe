import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String text;//texte du bouton
  final VoidCallback onPressed;//fonction à exécuter lorsque le bouton est pressé

  const PrimaryButton({
    Key? key, required this.text, required this.onPressed}) : super(key: key);//constructeur pour initialiser les propriétés du bouton

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
       style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary_color, // Couleur de fond du bouton
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12), // Espacement interne du bouton
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8), // Bordure arrondie du bouton
          ),
        ),
      onPressed: onPressed,// Associer la fonction onPressed au bouton
       child:
        Text(text,
         style: TextStyle(
          fontSize: 16,
           color: AppColors.secondary_color),));//style du texte du bouton
       
      
  }

}