import 'package:flutter/material.dart';
import '../theme/styles.dart';

class Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;

  const Header({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleStyle = AppTextStyles.heading,
    this.subtitleStyle = AppTextStyles.goldText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: titleStyle.copyWith(color: colors.onSurface),
        ),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: subtitleStyle.copyWith(color: colors.primary),
        ),
      ],
    );
  }
}
