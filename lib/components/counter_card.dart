import 'package:flutter/material.dart';
import '../theme/styles.dart';

class CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final Color? numberColor;
  final double? width;
  final double numberSize;
  final EdgeInsetsGeometry padding;
  final TextStyle labelStyle;

  const CounterCard({
    super.key,
    required this.label,
    required this.value,
    this.numberColor,
    this.width = 100,
    this.numberSize = 25,
    this.padding = const EdgeInsets.all(12),
    this.labelStyle = AppTextStyles.caption,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<int>(
            tween: IntTween(end: value),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            builder: (context, number, child) {
              return Text(
                '$number',
                semanticsLabel: '$value',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: numberColor ?? colors.primary,
                  fontSize: numberSize,
                ),
              );
            },
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: labelStyle.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
