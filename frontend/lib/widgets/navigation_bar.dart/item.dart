import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class Item extends StatelessWidget {
   final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const Item({super.key,
  required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(
          vertical: 8,
          horizontal: isSelected ? 16 : 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary_color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.blueGrey),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}