import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class CustomInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool requiredField;
  final String? hint;
  final Widget? suffixIcon;
  final Color fillColor;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final double focusedBorderWidth;
  final FocusNode? focusNode;
  final IconData? icon;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const CustomInput({
    super.key,
    required this.label,
    required this.controller,
    this.requiredField = false,
    this.hint,
    this.suffixIcon,
    this.fillColor = AppColors.background,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.focusedBorderWidth = 1,
    this.focusNode,

    this.icon,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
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
        labelText: label.isEmpty ? null : label,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.silver),
        suffixIcon: suffixIcon,
        labelStyle: AppTextStyles.goldText,
        filled: true,
        fillColor: fillColor,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: AppColors.gold,
            width: focusedBorderWidth,
          ),
        ),
      ),
    );
  }
}
