import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/styles.dart';

class CustomButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final FocusNode? focusNode;
  final bool outlined;
  final bool fullWidth;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double elevation;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;
  final TextStyle textStyle;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.focusNode,
    this.outlined = false,
    this.fullWidth = false,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 18,
    this.elevation = 3,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.textStyle = AppTextStyles.button,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  int? pressedPointer;

  bool get enabled => widget.onPressed != null;

  void startPress(PointerDownEvent event) {
    if (event.buttons != kPrimaryButton || pressedPointer != null) return;
    setState(() {
      pressedPointer = event.pointer;
    });
  }

  void endPress(PointerEvent event) {
    if (pressedPointer != event.pointer) return;
    setState(() {
      pressedPointer = null;
    });
  }

  void handlePress() {
    if (!enabled) return;

    HapticFeedback.lightImpact();

    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
    );

    final Widget button;

    if (widget.outlined) {
      button = OutlinedButton(
        focusNode: widget.focusNode,
        onPressed: enabled ? handlePress : null,

        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,

          side: BorderSide(
            color: enabled ? colors.primary : colors.outlineVariant,
            width: 1.5,
          ),

          shape: shape,
          minimumSize: const Size(0, 48),
          padding: widget.padding,
        ),

        child: buttonContent(),
      );
    } else {
      button = ElevatedButton(
        focusNode: widget.focusNode,
        onPressed: enabled ? handlePress : null,

        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,

          disabledBackgroundColor:
              widget.disabledBackgroundColor ??
              colors.onSurface.withValues(alpha: 0.12),

          disabledForegroundColor:
              widget.disabledForegroundColor ??
              colors.onSurface.withValues(alpha: 0.38),

          elevation: enabled ? widget.elevation : 0,
          shadowColor: colors.primary.withValues(alpha: 0.25),

          shape: shape,
          minimumSize: const Size(0, 48),
          padding: widget.padding,
        ),

        child: buttonContent(),
      );
    }

    return Listener(
      onPointerDown: enabled ? startPress : null,

      onPointerUp: endPress,

      onPointerCancel: endPress,

      child: AnimatedScale(
        scale: enabled && pressedPointer != null ? 0.96 : 1.0,

        duration: const Duration(milliseconds: 120),

        curve: Curves.easeOut,

        child: SizedBox(
          width: widget.fullWidth ? double.infinity : null,

          child: button,
        ),
      ),
    );
  }

  Widget buttonContent() {
    final trailingIcon = widget.trailingIcon;
    return Row(
      mainAxisSize: trailingIcon == null ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: trailingIcon == null
          ? MainAxisAlignment.center
          : MainAxisAlignment.spaceBetween,

      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon),
          if (trailingIcon == null) const SizedBox(width: 8),
        ],

        Flexible(
          child: Text(
            widget.label,
            style: widget.textStyle,
            textAlign: TextAlign.center,
          ),
        ),
        if (trailingIcon != null) Icon(trailingIcon),
      ],
    );
  }
}
