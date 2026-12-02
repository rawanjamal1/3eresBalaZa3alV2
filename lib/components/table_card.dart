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

  Widget chair(int index, int count) {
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
            color: index < occupied ? AppColors.turquoise : AppColors.silver,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleSeats = math.min(seats, 32);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? AppColors.selectedTable : AppColors.normalTable,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(color: AppColors.gold.withAlpha(70), blurRadius: 8),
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
                          chair(i, visibleSeats),

                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.background,
                            border: Border.all(color: AppColors.gold),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isVip ? 'VIP $number' : 'طاولة $number',
                                style: const TextStyle(
                                  color: AppColors.ivory,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '$occupied/$seats',
                                style: const TextStyle(
                                  color: AppColors.gold,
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
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),

            Text(
              selected ? 'الطاولة المختارة' : 'اختار الطاولة',
              style: TextStyle(
                color: selected ? AppColors.gold : AppColors.muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
