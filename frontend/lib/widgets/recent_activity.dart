import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/constants/app_icons.dart';

class RecentActivity extends StatelessWidget {
  const RecentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color:AppColors.secondary_color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: AppColors.Textprimary_color,
            blurRadius: 4,
          )
        ],
      ),

      child: Column(
        children: const [

          ActivityItem(
            icon: AppIcons.addPatient,
            text: "New patient registered",
          ),

          ActivityItem(
            icon: AppIcons.createAppointment,
            text: "Appointment created",
          ),

          ActivityItem(
            icon: AppIcons.updateDoctor,
            text: "Doctor updated profile",
          ),

          ActivityItem(
            icon: AppIcons.cancelAppointment,
            text: "Appointment cancelled",
          ),

        ],
      ),
    );
  }
}

class ActivityItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const ActivityItem({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [

          Icon(icon, size: 22, color: Colors.blue),

          const SizedBox(width: 10),

          Text(text),

        ],
      ),
    );
  }
}
