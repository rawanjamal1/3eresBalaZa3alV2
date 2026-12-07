import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool requiredField;
  final String? hint;
  final Widget? suffixIcon;
  final Color? fillColor;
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
    this.fillColor,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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

      style: TextStyle(color: colors.onSurface),

      decoration: InputDecoration(
        prefixIcon: icon == null ? null : Icon(icon, color: colors.primary),

        labelText: label.isEmpty ? null : label,
        hintText: hint,

        hintStyle: TextStyle(color: colors.onSurfaceVariant),

        suffixIcon: suffixIcon,

        labelStyle: TextStyle(color: colors.onSurfaceVariant),

        floatingLabelStyle: TextStyle(color: colors.primary),

        filled: true,

        fillColor: fillColor ?? theme.scaffoldBackgroundColor,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colors.primary,
            width: focusedBorderWidth,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colors.error),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colors.error,
            width: focusedBorderWidth,
          ),
        ),
      ),
    );
  }
}
