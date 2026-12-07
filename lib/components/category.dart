import 'package:flutter/material.dart';
import '../theme/colors.dart';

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final headingColor = theme.brightness == Brightness.light
        ? AppColors.bronze
        : colors.primary;

    final heading = Text(
      title,
      style: TextStyle(
        fontFamily: 'ElMessiri',
        fontSize: 23,
        color: headingColor,
      ),
    );
    final numberLabel = Text(
      number,
      style: TextStyle(color: colors.onSurfaceVariant),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 180;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (narrow)
              Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [heading, numberLabel],
              )
            else
              Row(
                spacing: 10,
                children: [
                  heading,
                  Expanded(child: Divider(color: colors.outlineVariant)),
                  numberLabel,
                ],
              ),
            const SizedBox(height: 12),
            if (leadCard != null) ...[leadCard!, const SizedBox(height: 10)],
            if (narrow)
              Column(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cards,
              )
            else
              IntrinsicHeight(
                child: Row(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
              ),
          ],
        );
      },
    );
  }
}
