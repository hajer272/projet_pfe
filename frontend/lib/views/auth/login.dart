import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/utils/validators.dart';
import 'package:projet_pfe/views/navigation/navigation.dart';
import 'package:projet_pfe/widgets/buttons/Primary_button.dart';
import 'package:projet_pfe/widgets/input/customtextfield.dart';
import 'package:projet_pfe/widgets/links/forget_password.dart';
import 'package:projet_pfe/widgets/links/sign_up.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Form(
          key: _formKey,
          child: Column(
          children: [
            SizedBox(height: 90,),
            Text("Login",
            style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.Textprimary_color,)),
            SizedBox(height: 50,),
            Customtextfield(
              hintText: "Email",
               controller: emailController,
                icon: Icons.email,
                validator: Validators.validateEmail),
            SizedBox(height: 30,),
            Customtextfield(
              hintText: "Password",
              controller: passwordController,
              icon: Icons.lock,
              isPassword: true,
              validator: Validators.validatePassword),
            SizedBox(height: 30),
            ForgetPasswordButton(),
             SizedBox(height: 30,),
            PrimaryButton(
              text: AppStrings.login,
               onPressed: () {
                 if (_formKey.currentState!.validate()) {
                      Navigator.push(context,
                              MaterialPageRoute(builder: (context) =>Navigation()));
                 } else {
                    print("Validation échouée");
                }

               }),
                SizedBox(height: 30,),
              SignUpRow()
          ],
        )
      ),
    ));
  }
}