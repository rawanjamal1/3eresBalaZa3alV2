import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class TableCard extends StatelessWidget {
  final int number;
  final int seats;
  final int occupied;
  final bool selected;
  final bool isVip;
  final VoidCallback onTap;

  const TableCard({
    super.key,
    required this.number,
    required this.seats,
    required this.occupied,
    required this.selected,
    this.isVip = false,
    required this.onTap,
  });

  Widget chair(int index, int count, ColorScheme colors, bool isDark) {
    final angle = (2 * math.pi * index / count) - math.pi / 2;

    final x = 78 + 65 * math.cos(angle);
    final y = 78 + 65 * math.sin(angle);

    return Positioned(
      left: x - 8,
      top: y - 6,
      child: Transform.rotate(
        angle: angle + math.pi / 2,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 16,
          height: 12,
          decoration: BoxDecoration(
            color: index < occupied
                ? colors.secondary
                : isDark
                ? const Color(0xFF665F72)
                : AppColors.silver,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final visibleSeats = math.min(seats, 32);

    final selectedColor = isDark
        ? const Color(0xFF514354)
        : AppColors.selectedTable;

    final normalColor = isDark ? colors.surface : AppColors.normalTable;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? selectedColor : normalColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(color: colors.primary.withAlpha(70), blurRadius: 8),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 156,
                    height: 156,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (int i = 0; i < visibleSeats; i++)
                          chair(i, visibleSeats, colors, isDark),

                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.scaffoldBackgroundColor,
                            border: Border.all(color: colors.primary),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isVip ? 'VIP $number' : 'طاولة $number',
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '$occupied/$seats',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (seats > 32)
              Text(
                'عرض 32 من $seats كرسي',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),

            Text(
              selected ? 'الطاولة المختارة' : 'اختار الطاولة',
              style: TextStyle(
                color: selected ? colors.primary : colors.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
