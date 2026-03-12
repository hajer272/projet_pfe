import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData lightTheme (){//package tbayen l'affichage mtaa l projet
    return ThemeData(
      primaryColor: AppColors.primary_color,
      scaffoldBackgroundColor: AppColors.background_color,
      textTheme: TextTheme(
        bodyMedium: TextStyle(color :Colors.black,
        fontSize: 16),//style de l'app
        
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary_color,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    

    );

  }
}