import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/models/User/user.dart';
import 'package:projet_pfe/views/RendezVous/rendez_vous_view.dart';
import 'package:projet_pfe/views/chat/ai_chat_screen.dart';
import 'package:projet_pfe/views/home/home.dart';
import 'package:projet_pfe/views/chat/conversations_list_view.dart';
import 'package:projet_pfe/views/profile/profile.dart';
import 'package:projet_pfe/widgets/navigation_bar.dart/custom_buttom.dart';

class Navigation extends StatefulWidget {
  final String token;
  final User user;
  final dynamic profile;
  final int initialIndex;
  const Navigation({super.key, required this.token, required this.user, this.profile, this.initialIndex = 0});

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  late final List<Widget> _screens = [
    Home(),
    AiChatScreen(token: widget.token, onBack: () => _onItemTap(0)),
    RendezVousView(),
    ConversationsListView(
      userId: widget.profile?.id?.toString() ?? widget.user.id.toString(), 
      isDoctor: false
    ),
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