import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_icons.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AppColors.primary_color,
          child: Column(
        children: [

          const SizedBox(height: 40),

          menuItem(AppIcons.dashboard, AppStrings.dashboardTitle),
          menuItem(AppIcons.doctor, AppStrings.doctor),// Add more menu items as needed
          menuItem(AppIcons.patient, AppStrings.patients),
          menuItem(AppIcons.appointment, AppStrings.appointments),
          menuItem(AppIcons.logout, AppStrings.logout),

        ],
      ),
    );
  }

  Widget menuItem(IconData icon, String title){
    return ListTile(
      leading: Icon(icon,color: AppColors.secondary_color),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.secondary_color),
      ),
      onTap: () {},
    );
  }
}