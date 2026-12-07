import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class TableCard extends StatelessWidget {
  static const maxVisibleSeats = 32;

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

  Widget chair(int index, int count, Color color, Duration duration) {
    final angle = (2 * math.pi * index / count) - math.pi / 2;

    final x = 78 + 65 * math.cos(angle);
    final y = 78 + 65 * math.sin(angle);

    return Positioned(
      left: x - 8,
      top: y - 6,
      child: Transform.rotate(
        angle: angle + math.pi / 2,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          width: 16,
          height: 12,
          decoration: BoxDecoration(
            color: color,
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

    final visibleSeats = math.min(seats, maxVisibleSeats);
    final visibleOccupied = math.min(occupied, visibleSeats);
    final emptyChairColor = isDark ? const Color(0xFF665F72) : AppColors.silver;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    final selectedColor = isDark
        ? const Color(0xFF514354)
        : AppColors.selectedTable;

    final normalColor = isDark ? colors.surface : AppColors.normalTable;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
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
                          chair(
                            i,
                            visibleSeats,
                            i < visibleOccupied
                                ? colors.secondary
                                : emptyChairColor,
                            duration,
                          ),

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

            if (seats > maxVisibleSeats)
              Text(
                'عرض $maxVisibleSeats من $seats كرسي',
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
