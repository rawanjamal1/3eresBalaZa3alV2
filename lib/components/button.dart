import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FocusNode? focusNode;
  final bool outlined;
  final bool fullWidth;
  final EdgeInsetsGeometry padding;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;
  final TextStyle textStyle;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.outlined = false,
    this.fullWidth = false,
    this.padding = const EdgeInsets.all(16),
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.textStyle = AppTextStyles.button,
  });

  @override
  Widget build(BuildContext context) {
    final Widget button;

    if (outlined) {
      button = OutlinedButton(
        focusNode: focusNode,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold),
          padding: padding,
        ),
        child: buttonContent(),
      );
    } else {
      button = ElevatedButton(
        focusNode: focusNode,
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: disabledBackgroundColor,
          disabledForegroundColor: disabledForegroundColor,
          padding: padding,
        ),
        child: buttonContent(),
      );
    }

    return SizedBox(width: fullWidth ? double.infinity : null, child: button);
  }

  Widget buttonContent() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
        Flexible(
          child: Text(label, style: textStyle, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
