import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';

import 'package:projet_pfe/widgets/cards/doctor_card.dart'; 
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F4F1),
      body: SafeArea(
        child: ListView.builder(
          itemCount: AppStrings.doctors.length,
          itemBuilder: (context, index) {
            final doctor = AppStrings.doctors[index];
            return DoctorCard(
              name: doctor["name"]!,
              speciality: doctor["speciality"]!,
            );
          },
        ),
      ),
    );
  }
}