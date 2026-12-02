import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class CustomInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool requiredField;
  final FocusNode? focusNode;
  final IconData? icon;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const CustomInput({
    super.key,
    required this.label,
    required this.controller,
    this.requiredField = false,
    this.focusNode,

    this.icon,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,

      validator: (value) {
        if (requiredField && (value == null || value.trim().isEmpty)) {
          return 'هالخانة إجبارية';
        }

        return null;
      },

      style: AppTextStyles.body,

      decoration: InputDecoration(
        prefixIcon: icon == null ? null : Icon(icon, color: AppColors.gold),
        labelText: label,
        labelStyle: AppTextStyles.goldText,
        filled: true,
        fillColor: AppColors.background,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
      ),
    );
  }
}
