import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/services/auth/auth_service.dart';
import 'package:projet_pfe/widgets/buttons/Primary_button.dart';
import 'package:projet_pfe/widgets/input/customtextfield.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;
  String? errorMessage;
  final AuthService _authService = AuthService();

  void _sendReset() async{//yetfa9ed champ email 
    if (emailController.text.trim().isEmpty){
      setState(() => errorMessage = "Veuillez entrer votre email");
      return;
    }
    setState(() {
      _isLoading = true;
      errorMessage = null;
    });
    try{
      final String email = emailController.text.trim().toLowerCase();
      await _authService.forgotPassword(email);
      if(mounted) setState(() => _emailSent = true);
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lien de réinitialisation envoyé à votre email ✔")),
        );
      }
    }catch (e){
      setState(() {
        errorMessage = "User non trouvé ou erreur serveur";
      });
    }finally{
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background_color,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 50),

                  const Text(
                    "Mot de passe oublié",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: AppColors.Textprimary_color,
                    ),
                  ),

                  const SizedBox(height: 30),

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

                  const SizedBox(height: 10),

                  Customtextfield(
                    hintText: "entrez votre email",
                    controller: emailController,
                    icon: Icons.email,
                    validator: Validators.validateEmail,
                  ),

                  const SizedBox(height: 60),

                  _isLoading 
                    ? const CircularProgressIndicator(color: AppColors.primary_color)
                    : PrimaryButton(
                        text: AppStrings.send_link,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _sendReset();
                          }
                        },
                      ),
                  if (errorMessage != null) 
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                    ),
                  if (_emailSent)
                    const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text("Email envoyé ! Vérifiez votre boîte de réception.", 
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}