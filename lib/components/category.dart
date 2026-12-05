import 'package:flutter/material.dart';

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
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 23,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(child: Divider(color: colors.outlineVariant)),
            const SizedBox(width: 15),
            Text(number, style: TextStyle(color: colors.primary)),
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
