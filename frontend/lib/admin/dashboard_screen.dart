import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_icons.dart';
import 'package:projet_pfe/widgets/recent_activity.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/admin_sidebar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,

      body: Row(//permet d’avoir sidebar à gauche + contenu à droite
        children: [

          const AdminSidebar(),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    AppStrings.dashboardTitle,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.Textprimary_color
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      dashboardCard(AppStrings.doctor, "12",AppIcons.doctor),
                      const SizedBox(width: 20),
                      dashboardCard(AppStrings.patients, "45",AppIcons.patient),
                      const SizedBox(width: 20),
                      dashboardCard(AppStrings.appointments, "20",AppIcons.appointment),
                    ],
                  ),
                  SizedBox(height: 30,),
                  Text(
                    "Recent Activity",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.Textprimary_color
                    ),
                  ),
                  SizedBox(height: 15,),
                  const RecentActivity(),

                ],
              ),
            ),
          )

        ],
      ),
    );
  }

  Widget dashboardCard(String title,String number,IconData icon){// Card pour afficher les stats (ex: nombre de médecins)
  //car je peux réutiliser la card
    return Expanded(
      child: Container(
      
      height: 110,

      decoration: BoxDecoration(
        color: AppColors.secondary_color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [//
         BoxShadow(
          color: AppColors.Textprimary_color,
          blurRadius: 5,
          offset: Offset(0,3),// Ombre légère pour donner du relief
        ),]
      ),
      child: Padding(padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        
            Text(
              number,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.Textprimary_color
              ),
            ),
        
            Text(title)
        
          ],
        ),
        Icon(
          icon, 
          size: 35,
          color: AppColors.primary_color)
      ],)))
    );
  }
}