import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/auth_provider.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/services/auth/auth_service.dart';
import 'package:projet_pfe/widgets/buttons/Primary_button.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/auth/login.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/widgets/input/customTextfield.dart';
import 'package:projet_pfe/models/Patient/patient.dart';
import 'package:dio/dio.dart'; // Import pour DioException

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
  final TextEditingController confirmPasswordController =TextEditingController();

  bool _isLoading = false;
  String? errorMessage;
  final AuthService _authService = AuthService();

  @override
  void dispose(){
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    firstNameController.dispose();
    super.dispose();
  }

  void register() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      errorMessage = null;
    });

    try {
      final String email = emailController.text.trim().toLowerCase();
      final String password = passwordController.text.trim();
      // On remplace les espaces par des underscores pour le username (Strapi peut rejeter les espaces)
      final String username = "${firstNameController.text.trim()}_${nameController.text.trim()}".replaceAll(' ', '_');

      print("DEBUG: Registration attempt for $email as $username");
      
      // 🔑 IMPORTANT : Vider toute session existante avant de s'inscrire
      // Évite que l'ancienne session d'un médecin redirige le nouvel utilisateur
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();

      // 1. Inscription
      await _authService.register(
        username: username,
        email: email,
        password: password,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compte créé avec succès ! Connectez-vous.'),
            backgroundColor: AppColors.primary_color,
          ),
        );

        // 2. Navigation vers la page Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const Login(),
          ),
        );
      }
    } catch (e) {
      String message = "Erreur lors de l'inscription";
      
      if (e is DioException) {
        print("DEBUG: Dio Error Response: ${e.response?.data}");
        if (e.response != null && e.response!.data is Map) {
          // Strapi renvoie souvent l'erreur dans 'message' ou 'error'
          message = e.response!.data['message'] ?? 
                    (e.response!.data['error'] != null ? e.response!.data['error']['message'] : null) ?? 
                    e.toString();
        }
      } else {
        message = e.toString();
      }

      setState(() {
        errorMessage = message;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Form(
            key: _formKey,
            child: Column(
            children: [
              const SizedBox(height: 40),

              const Text(
                "S'inscrire",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
               const SizedBox(height: 10),
               const Text(
                "Créez un compte pour accéder à toutes les fonctionnalités de l'application.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.Textsecondary_color),
               ),
               const SizedBox(height: 20),



              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Nom",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Nom",
                      controller: nameController,
                      icon: Icons.person,
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Le nom est requis"
                              : null,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Prénom",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Prénom",
                      controller: firstNameController,
                      icon: Icons.person_outline,
                      validator: (value) => value == null || value.isEmpty
                          ? "Le prénom est requis"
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
                        "Mot de passe",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Mot de passe",
                      controller: passwordController,
                      icon: Icons.lock,
                      isPassword: true,
                      validator: Validators.validatePassword,
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Confirmer le mot de passe",
                        style: TextStyle(
                          color: AppColors.Textprimary_color,
                          fontSize: 19,
                        ),
                      ),
                    ),

                    Customtextfield(
                      hintText: "Confirmer le mot de passe",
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

              
              _isLoading
                  ? const CircularProgressIndicator()
                  : PrimaryButton(
                      text: AppStrings.sign_up,
                      onPressed: register,
                    ),

              const SizedBox(height: 5),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Text("Déjà inscrit ?"),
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
                      "Connexion",
                      style: TextStyle(color: AppColors.primary_color),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}