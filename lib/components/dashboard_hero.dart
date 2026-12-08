import 'dart:math' as math;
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
    final preparationMessage = Text(
      'يلا نبلّش التحضيرات! أول خطوة نرتّب مطرح للمعازيم.',
      style: AppTextStyles.body.copyWith(color: colors.onSurface, fontSize: 13),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? colors.surface : AppColors.lightSurface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(26),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 310;
          final wide = constraints.maxWidth >= 650;
          final mascotSize = math.min(
            compact ? 80.0 : 117.5,
            constraints.maxWidth * 0.42,
          );
          final gap = math.min(wide ? 24.0 : 8.0, constraints.maxWidth * 0.1);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 570),
                  child: Row(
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
                            if (wide && currentWedding == null) ...[
                              const SizedBox(height: 8),
                              preparationMessage,
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: gap),
                      SizedBox.square(
                        dimension: mascotSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: mascotSize * 0.8,
                              height: mascotSize * 0.8,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Positioned.fill(child: mascot),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (currentWedding != null) ...[
                const SizedBox(height: 12),
                weddingSummary(
                  context,
                  currentWedding,
                  narrow: constraints.maxWidth < 180,
                ),
              ] else if (!wide) ...[
                const SizedBox(height: 12),
                preparationMessage,
              ],
            ],
          );
        },
      ),
    );
  }

  Widget weddingSummary(
    BuildContext context,
    Wedding wedding, {
    required bool narrow,
  }) {
    final colors = Theme.of(context).colorScheme;
    final seated = wedding.totalSeated;
    final progress = seated / wedding.totalGuests;
    final percentage = '${(progress * 100).round()}%';
    final attendance = wedding.attendance;

    Widget counter(String label, int value) {
      return CounterCard(
        label: label,
        value: value,
        width: null,
        numberSize: 20,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        labelStyle: AppTextStyles.caption.copyWith(fontSize: 11),
      );
    }

    final counters = [
      counter('كل المعازيم', wedding.totalGuests),
      counter('صار عندن مطرح', seated),
      counter('عدد الطاولات', wedding.tableCount),
    ];
    final progressLabel = Text(
      'تقدّم توزيع المعازيم',
      style: TextStyle(color: colors.onSurface, fontSize: 12),
    );
    final progressValue = Text(
      percentage,
      style: TextStyle(color: colors.onSurface, fontSize: 13),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flex(
          direction: narrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: narrow
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.center,
          spacing: 6,
          children: [
            for (final card in counters)
              if (narrow) card else Expanded(child: card),
          ],
        ),
        const SizedBox(height: 10),
        if (narrow)
          Wrap(spacing: 6, children: [progressLabel, progressValue])
        else
          Row(
            children: [
              Expanded(child: progressLabel),
              progressValue,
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
        if (attendance.registered > 0) ...[
          const SizedBox(height: 10),
          Text(
            'وصلوا ${attendance.arrived} من ${attendance.registered} معزوم',
            style: TextStyle(color: colors.onSurface, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
