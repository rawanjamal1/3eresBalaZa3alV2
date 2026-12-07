import 'package:flutter/material.dart';

class Category extends StatelessWidget {
  final String number;
  final String title;
  final Widget? leadCard;
  final List<Widget> cards;

  const Category({
    super.key,
    required this.number,
    required this.title,
    this.leadCard,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
            const SizedBox(width: 10),
            Expanded(child: Divider(color: colors.outlineVariant)),
            const SizedBox(width: 10),
            Text(number, style: TextStyle(color: colors.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 12),
        if (leadCard != null) ...[leadCard!, const SizedBox(height: 10)],
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int index = 0; index < cards.length; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: cards[index]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
