import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';

class Customtextfield extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final bool isPassword;
  final String? Function(String?)? validator;
  final IconData icon;

  const Customtextfield({
    Key? key,
    required this.hintText,
    required this.controller,
    required this.icon,
    this.isPassword = false,
    this.validator,
  }) : super(key: key);

  @override
  State<Customtextfield> createState() => _CustomtextfieldState();
}

class _CustomtextfieldState extends State<Customtextfield> {

  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,// Set the controller for the text field

      obscureText: widget.isPassword ? obscureText : false,// Obscure text if it's a password field

      validator: widget.validator,// Set the validator for form validation

      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: TextStyle(color: Colors.grey[600]),
         filled: true,
         fillColor: Colors.grey[200],
        prefixIcon: Icon(widget.icon,
        color: AppColors.primary_color,),

        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off
                      : Icons.visibility,
                      color: AppColors.primary_color,
                ),
                onPressed: () {
                  setState(() {
                    obscureText = !obscureText;
                  });
                },
              )
            : null,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: AppColors.primary_color, width: 2),
        ),
      ),
    );
  }
}