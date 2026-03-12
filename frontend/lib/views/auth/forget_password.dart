import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/widgets/input/customtextfield.dart';
class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 50),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 90),
                const Text(
                  "Forget Password",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.Textprimary_color,
                  ),
                ),
                const SizedBox(height: 30),

                // Champ Email avec Customtextfield + Validators
                Customtextfield(
                  hintText: "Email",
                  controller: emailController,
                  icon: Icons.email,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 90),

                // Bouton Send Link
                Container(
                  height: 54,
                  width: 310,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C6A57),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: CupertinoButton(
                    child: const Text(
                      "Send link",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // Validation OK → navigation
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Navigation(),
                          ),
                        );
                      } else {
                        print("Email invalide");
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}