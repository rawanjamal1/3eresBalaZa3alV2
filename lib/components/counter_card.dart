import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final Color numberColor;

  const CounterCard({
    super.key,
    required this.label,
    required this.value,
    this.numberColor = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text('$value', style: TextStyle(color: numberColor, fontSize: 25)),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
