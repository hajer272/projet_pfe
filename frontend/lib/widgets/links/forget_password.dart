import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/auth/forget_password.dart';

class ForgetPasswordButton extends StatelessWidget {
  const ForgetPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ForgetPassword(),
            ),
          );
        },
        child: const Text(
          "Mot de passe oublié ?",
          style: TextStyle(
            color: AppColors.primary_color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}