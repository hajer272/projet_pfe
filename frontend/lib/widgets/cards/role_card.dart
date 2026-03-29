import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class RoleCard extends StatelessWidget {
  final String title;
  final String value;
  final String selectedRole;
  final IconData icon;
  final Function(String) onTap;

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
    final bool isSelected = selectedRole == value;

    return GestureDetector(
      onTap: () {
        onTap(value); // ✅ appel du parent
      },
      child: Container(
        width: 130,
        height: 90,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0C6A57) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF0C6A57),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: isSelected ? Colors.white : const Color(0xFF0C6A57),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF0C6A57),
              ),
            )
          ],
        ),
      ),
    );
  }
}