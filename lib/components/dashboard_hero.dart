import 'package:flutter/material.dart';
import '../models/wedding.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';
import 'counter_card.dart';

class DashboardHero extends StatelessWidget {
  final Wedding? wedding;
  final Widget mascot;

  const DashboardHero({super.key, required this.wedding, required this.mascot});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final currentWedding = wedding;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? colors.surface : AppColors.lightSurface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 310;
              return Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'العرس عَ ذوقك!',
                          style: AppTextStyles.dashboardTitle.copyWith(
                            color: colors.onSurface,
                            fontSize: compact ? 28 : 38,
                          ),
                        ),
                        Text(
                          'كل التفاصيل بإيدك... والزعل ممنوع',
                          style: AppTextStyles.dashboardSubtitle.copyWith(
                            color: dark
                                ? AppColors.selectedTable
                                : AppColors.bronze,
                            fontSize: compact ? 14 : 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: compact ? 64 : 94,
                    height: compact ? 64 : 94,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: mascot,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          if (currentWedding == null)
            Text(
              'يلا نبلّش التحضيرات! أول خطوة نرتّب مطرح للمعازيم.',
              style: AppTextStyles.body.copyWith(
                color: colors.onSurface,
                fontSize: 13,
              ),
            )
          else
            weddingSummary(context, currentWedding),
        ],
      ),
    );
  }

  Widget weddingSummary(BuildContext context, Wedding wedding) {
    final colors = Theme.of(context).colorScheme;
    final seated = wedding.totalSeated;
    final progress = seated / wedding.totalGuests;
    final percentage = '${(progress * 100).round()}%';

    Widget counter(String label, int value) {
      return Expanded(
        child: CounterCard(
          label: label,
          value: value,
          width: null,
          numberSize: 20,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          labelStyle: AppTextStyles.caption.copyWith(fontSize: 11),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            counter('كل المعازيم', wedding.totalGuests),
            const SizedBox(width: 6),
            counter('صار عندن مطرح', seated),
            const SizedBox(width: 6),
            counter('عدد الطاولات', wedding.tableCount),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                'تقدّم توزيع المعازيم',
                style: TextStyle(color: colors.onSurface, fontSize: 12),
              ),
            ),
            Text(
              percentage,
              style: TextStyle(color: colors.onSurface, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progress,
          semanticsLabel: 'تقدّم توزيع المعازيم',
          semanticsValue: percentage,
          minHeight: 6,
          borderRadius: BorderRadius.circular(8),
          color: colors.secondary,
          backgroundColor: colors.outlineVariant,
        ),
      ],
    );
  }
}
