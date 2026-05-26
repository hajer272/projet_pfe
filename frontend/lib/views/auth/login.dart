import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/models/Patient/patient.dart';
import 'package:projet_pfe/models/User/user.dart';
import 'package:projet_pfe/services/auth/auth_service.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/views/doctor/doctor_home.dart';
import 'package:projet_pfe/widgets/buttons/Primary_button.dart';
import 'package:projet_pfe/widgets/input/customtextfield.dart';
import 'package:projet_pfe/widgets/links/forget_password.dart';
import 'package:projet_pfe/widgets/links/sign_up.dart';
import 'package:dio/dio.dart';
import 'package:projet_pfe/core/service/api_service.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/auth_provider.dart';


class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  
  final AuthService authService = AuthService();
  
  @override
  void initState() {
    super.initState();
    // Redirection automatique si déjà connecté
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        _navigateToHome(auth);
      }
    });
  }

  void _navigateToHome(AuthProvider auth) {
    if (auth.user?.userRole == 'doctor') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DoctorHome(
            token: auth.token!, 
            user: auth.user!
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Navigation(
            token: auth.token!,
            user: auth.user!,
            profile: auth.profil,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

Future<void> _login() async {
  // 1. On valide le formulaire
  if (!_formKey.currentState!.validate()) return;

  // 2. On récupère le Provider (sans écouter les changements, juste pour appeler la méthode)
  final auth = context.read<AuthProvider>();

  // 3. On appelle la méthode login du Provider
  final success = await auth.login(
    emailController.text.trim(),
    passwordController.text,
  );

  // Si le widget n'est plus affiché, on s'arrête
  if (!mounted) return;

  if (success) {
    print("DEBUG: Login successful, navigating... Role: ${auth.user?.userRole}");
    // 4. Si la connexion réussit, on redirige selon le rôle
    // On utilise les données qui sont maintenant stockées dans le Provider
    _navigateToHome(auth);
  } else {
    // 5. Si ça échoue, on affiche l'erreur du Provider
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(auth.errorMessage ?? 'Email ou mot de passe incorrect.'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.status == AuthStatus.loading;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 50),
                const Text(
                  "Bienvenue",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.Textprimary_color,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Connectez-vous pour accéder à votre compte.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.Textsecondary_color,
                  ),
                ),
                const SizedBox(height: 40),
                
                Padding(
                  padding: const EdgeInsets.only(left: 25, right: 25),
                  child: Column(
                    children: [
                      const Align(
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
                        hintText: "entrez votre e-mail",
                        controller: emailController,
                        icon: Icons.email,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 30),
                      const Align(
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
                        hintText: "entrez votre mot de passe",
                        controller: passwordController,
                        icon: Icons.lock,
                        isPassword: true,
                        validator: Validators.validatePassword,
                      ),
                      const SizedBox(height: 30),
                      const ForgetPasswordButton(),
                      const SizedBox(height: 30),
                       PrimaryButton(
                        text: AppStrings.login,
                        isLoading: auth.isLoading, // Le bouton tournera si auth.isLoading est vrai
                        onPressed: _login,         // On garde _login ici
                     ),
                      const SizedBox(height: 30),
                      const SignUpRow(),
                    ],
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