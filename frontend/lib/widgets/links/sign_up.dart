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
        const Text("Don't have an account?"),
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
            "Sign Up",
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