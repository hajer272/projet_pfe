import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/widgets/buttons/Primary_button.dart';

import 'package:projet_pfe/widgets/cards/role_card.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/auth/login.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/widgets/input/customTextfield.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String selectedRole = 'patient';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 90),

              const Text(
                "Sign Up",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 30),

              // Roles
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RoleCard(
                    title: 'Patient',
                    value: 'patient',
                    icon: Icons.person,
                    selectedRole: selectedRole,
                    onTap: (value) {
                      setState(() => selectedRole = value);
                    },
                  ),
                  const SizedBox(width: 16),
                  RoleCard(
                    title: 'Médecin',
                    value: 'doctor',
                    icon: Icons.local_hospital,
                    selectedRole: selectedRole,
                    onTap: (value) {
                      setState(() => selectedRole = value);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Name",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Name",
                      controller: nameController,
                      icon: Icons.person,
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Name is required"
                              : null,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "First Name",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "First Name",
                      controller: firstNameController,
                      icon: Icons.person_outline,
                      validator: (value) => value == null || value.isEmpty
                          ? "First Name is required"
                          : null,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Email",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Email",
                      controller: emailController,
                      icon: Icons.email,
                      validator: Validators.validateEmail,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Password",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Password",
                      controller: passwordController,
                      icon: Icons.lock,
                      isPassword: true,
                      validator: Validators.validatePassword,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Confirm Password",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Confirm Password",
                      controller: confirmPasswordController,
                      icon: Icons.lock_outline,
                      isPassword: true,
                      validator: (value) =>
                          Validators.validateConfirmPassword(
                              value, passwordController.text),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ✅ BOUTON CORRIGÉ
              PrimaryButton(
                text: AppStrings.sign_up,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Navigation(),
                      ),
                    );
                  }
                },
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already registered?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Login(),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(color: AppColors.primary_color),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}