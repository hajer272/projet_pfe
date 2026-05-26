import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/auth/register.dart';
class SignUpRow extends StatelessWidget {
  const SignUpRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Vous n'avez pas de compte ?"),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const Register()
              ),
            );
          },
          child: const Text(
            "S'inscrire",
            style: TextStyle(
              color: AppColors.primary_color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}