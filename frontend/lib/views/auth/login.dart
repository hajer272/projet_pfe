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
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

 void _login() async {
  if (_formKey.currentState!.validate()) {
    try {
      final result = await authService.login(
        emailController.text.trim().toLowerCase(),
        passwordController.text,
      );
      String token = result['token'];
      User user = result['user'];
      dynamic profile = result['profile'];
      
      // ✅ AJOUTER CETTE LIGNE ICI — enregistre le token pour tous les appels suivants
      ApiService().setToken(token);
      
      print("DEBUG: User Role = ${user.user_role}");
      print("✅ Token enregistré : $token");

      if (!mounted) return;
      
      // ✅ Enregistrer les infos dans SharedPreferences pour les autres services
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt', token);
      await prefs.setString('userId', user.id.toString());
      await prefs.setString('username', user.username);
      await prefs.setString('email', user.email ?? '');
      await prefs.setString('role', user.user_role ?? 'patient');

      if (user.user_role == 'doctor') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorHome(token: token, user: user),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => Navigation(token: token, user: user, profile: profile),
          ),
        );
      }
      } catch (e) {
        String message = "Login failed";
        if (e is DioException) {
          if (e.response != null && e.response!.data is Map) {
            message = e.response!.data['message'] ?? 
                      (e.response!.data['error'] != null ? e.response!.data['error']['message'] : null) ?? 
                      e.toString();
          }
        } else {
          message = e.toString();
        }
        
        print("ERROR: $message");
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 90),
              const Text(
                "Welcome",
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.Textprimary_color,
                ),
              ),
              const SizedBox(height: 50),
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
                      hintText: "enter your email",
                      controller: emailController,
                      icon: Icons.email,
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 30),
                    const Align(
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
                      hintText: "enter your password",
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
                      onPressed: _login, // Appel direct à la méthode _login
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
    );
  }
}