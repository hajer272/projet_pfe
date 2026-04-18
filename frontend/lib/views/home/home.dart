import 'package:flutter/material.dart';
import 'package:projet_pfe/widgets/lists/doctor_list.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F4F1),
      body: const SafeArea(
        child: DoctorList(),
      ),
    );
  }
}