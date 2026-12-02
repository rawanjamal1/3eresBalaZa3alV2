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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, textAlign: TextAlign.center, style: titleStyle),
        Text(subtitle, textAlign: TextAlign.center, style: subtitleStyle),
      ],
    );
  }
}
