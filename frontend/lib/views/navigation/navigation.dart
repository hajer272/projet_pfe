import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/home/home.dart';
import 'package:projet_pfe/views/favorite/favorite.dart';
import 'package:projet_pfe/views/reservation/reservation.dart';
import 'package:projet_pfe/views/profile/profile.dart';
import 'package:projet_pfe/widgets/navigation_bar.dart/custom_buttom.dart';

class Navigation extends StatefulWidget {
  const Navigation({super.key});

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    Home(),
    Favorite(),
    Reservation(),
    Profile(),
  ];

  void _onItemTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: _screens[_selectedIndex],
      bottomNavigationBar:CustomBottom(
        selectedIndex: _selectedIndex,
        onTap: _onItemTap,
      ),
    );
  }
}