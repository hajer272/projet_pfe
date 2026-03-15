import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class RoleCard extends StatelessWidget {
  final String title;         // Nom du rôle (ex: Patient / Médecin)
  final String value;         // Valeur interne (ex: "patient", "doctor")
  final String selectedRole;  // Valeur actuellement sélectionnée
  final IconData icon;        // Icone pour le rôle
  final Function(String) onTap; // Callback quand on clique

  const RoleCard({
    super.key,
    required this.title,
    required this.value,
    required this.selectedRole,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Vérifie si cette card est sélectionnée
    final bool isSelected = selectedRole == value;

    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary_color : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.primary_color : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color:AppColors.dot_color.withOpacity(0.2),
              blurRadius: 5,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: isSelected ? Colors.white : AppColors.primary_color),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.secondary : AppColors.secondary_color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}