import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class Category extends StatelessWidget {
  final String number;
  final String title;
  final List<Widget> cards;

  const Category({
    super.key,
    required this.number,
    required this.title,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 23,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(width: 15),
            const Expanded(child: Divider(color: AppColors.border)),
            const SizedBox(width: 15),
            Text(number, style: AppTextStyles.goldText),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 550
                ? cards.length
                : constraints.maxWidth >= 280
                ? 2
                : 1;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio:
                  ((constraints.maxWidth - (columns - 1) * 10) / columns) / 145,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
