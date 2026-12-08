import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class AppToast {
  AppToast._();

  static ({ToastificationItem item, ToastificationType type, String message})?
  _active;

  static void success(BuildContext context, String message) =>
      _show(context, message, ToastificationType.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, ToastificationType.error);

  static void warning(BuildContext context, String message) =>
      _show(context, message, ToastificationType.warning);

  static void info(BuildContext context, String message) =>
      _show(context, message, ToastificationType.info);

  static void _show(
    BuildContext context,
    String message,
    ToastificationType type,
  ) {
    final previous = _active;
    if (previous != null) {
      if (previous.type == type && previous.message == message) return;

      if (toastification.findToastificationItem(previous.item.id) != null) {
        toastification.dismiss(previous.item, showRemoveAnimation: false);
      } else {
        // Toastification adds a new item at the end of the frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          toastification.dismiss(previous.item, showRemoveAnimation: false);
        });
      }
    }

    final colors = Theme.of(context).colorScheme;
    final (icon, accent, seconds) = switch (type) {
      ToastificationType.success => (
        Icons.check_circle_outline,
        colors.secondary,
        3,
      ),
      ToastificationType.error => (Icons.error_outline, colors.error, 6),
      ToastificationType.warning => (
        Icons.warning_amber_rounded,
        AppColors.selectedTable,
        5,
      ),
      _ => (Icons.info_outline, colors.primary, 4),
    };
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final desktop = MediaQuery.sizeOf(context).width >= 700;

    void forget(ToastificationItem item) {
      if (_active?.item == item) _active = null;
    }

    final item = toastification.showCustom(
      context: context,
      direction: TextDirection.rtl,
      alignment: desktop ? Alignment.bottomRight : Alignment.bottomCenter,
      autoCloseDuration: Duration(seconds: seconds),
      // AnimatedList needs a nonzero duration when a new item is replaced.
      animationDuration: reducedMotion
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 160),
      animationBuilder: (context, animation, alignment, child) {
        return reducedMotion
            ? child
            : FadeTransition(opacity: animation, child: child);
      },
      callbacks: ToastificationCallbacks(onAutoCompleteCompleted: forget),
      builder: (context, item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: accent.withValues(alpha: 0.55)),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
            child: LayoutBuilder(
              builder: (context, constraints) => Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: [
                    if (constraints.maxWidth >= 120) ...[
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: accent,
                        child: Icon(icon, size: 19, color: AppColors.dark),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          message,
                          style: AppTextStyles.body.copyWith(
                            color: colors.onSurface,
                            fontFamily: 'Alexandria',
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    SizedBox.square(
                      dimension: math.min(44, constraints.maxWidth / 2),
                      child: IconButton(
                        tooltip: 'سكّر الإشعار',
                        padding: EdgeInsets.zero,
                        iconSize: 19,
                        color: colors.onSurfaceVariant,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          forget(item);
                          toastification.dismiss(item);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    _active = (item: item, type: type, message: message);
  }
}
