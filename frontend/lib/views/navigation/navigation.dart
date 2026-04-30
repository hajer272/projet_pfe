import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/models/User/user.dart';
import 'package:projet_pfe/views/Appointment/Appointment.dart';
import 'package:projet_pfe/views/chat/ai_chat_screen.dart';
import 'package:projet_pfe/views/home/home.dart';
import 'package:projet_pfe/views/chat/conversations_list_view.dart';
import 'package:projet_pfe/views/profile/profile.dart';
import 'package:projet_pfe/widgets/navigation_bar.dart/custom_buttom.dart';

class Navigation extends StatefulWidget {
  final String token;
  final User user;
  final dynamic profile;
  const Navigation({super.key, required this.token, required this.user, this.profile});

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int _selectedIndex = 0;

  late final List<Widget> _screens = [
    Home(),
    AiChatScreen(token: widget.token, onBack: () => _onItemTap(0)),
    Appointment(),
    ConversationsListView(userId: widget.user.id.toString(), isDoctor: false),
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