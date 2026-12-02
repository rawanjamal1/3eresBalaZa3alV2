import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final Color numberColor;
  final double? width;
  final double numberSize;
  final EdgeInsetsGeometry padding;
  final TextStyle labelStyle;

  const CounterCard({
    super.key,
    required this.label,
    required this.value,
    this.numberColor = AppColors.gold,
    this.width = 100,
    this.numberSize = 25,
    this.padding = const EdgeInsets.all(12),
    this.labelStyle = AppTextStyles.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(color: numberColor, fontSize: numberSize),
          ),
          Text(label, textAlign: TextAlign.center, style: labelStyle),
        ],
      ),
    );
  }
}
