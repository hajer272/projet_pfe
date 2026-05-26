import 'package:flutter/material.dart';
import 'item.dart'; 

class CustomBottom extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const CustomBottom({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false, // only care about bottom padding for navigation bar
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Item(
              icon: Icons.home,
              label: "Accueil",
              isSelected: selectedIndex == 0,
              onTap: () => onTap(0),
            ),
            Item(
              icon: Icons.smart_toy,
              label: "IA",
              isSelected: selectedIndex == 1,
              onTap: () => onTap(1),
            ),
            Item(
              icon: Icons.calendar_month,
              label: "Rdv",
              isSelected: selectedIndex == 2,
              onTap: () => onTap(2),
            ),
            Item(
              icon: Icons.chat,
              label: "Chat",
              isSelected: selectedIndex == 3,
              onTap: () => onTap(3),
            ),
            Item(
              icon: Icons.person,
              label: "Profil",
              isSelected: selectedIndex == 4,
              onTap: () => onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}