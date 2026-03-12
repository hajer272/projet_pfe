import 'package:flutter/material.dart';

class DoctorCard extends StatelessWidget {
  final String name;
  final String speciality;

  const DoctorCard({super.key, required this.name, required this.speciality});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.medical_services, color: Color(0xFF0C6A57), size: 28),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(speciality, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}