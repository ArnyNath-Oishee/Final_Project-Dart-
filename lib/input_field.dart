import 'package:flutter/material.dart';

class InputField extends StatelessWidget {
  final controller, keyBoardType, label, hint, icon, validator;
  const InputField({
    super.key,
    required this.controller,
    required this.keyBoardType,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyBoardType,
      obscureText: keyBoardType == TextInputType.visiblePassword ? true : false,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(50)),
        ),
      ),
    );
  }
}
