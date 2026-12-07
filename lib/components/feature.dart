import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class Feature extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? accent;
  final bool featured;

  const Feature({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.accent,
    this.featured = false,
  });

  @override
  State<Feature> createState() => _FeatureState();
}

class _FeatureState extends State<Feature> {
  bool pressed = false;
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final borderRadius = BorderRadius.circular(22);
    final accent = widget.accent ?? colors.primary;
    final featured = widget.featured;
    final inkColor = featured ? colors.onPrimary : colors.primary;
    final foreground = featured ? colors.onPrimary : colors.onSurface;
    final surface = featured
        ? colors.primary
        : Color.alphaBlend(accent.withValues(alpha: 0.12), colors.surface);

    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            fontFamily: 'ElMessiri',
            fontWeight: FontWeight.w700,
            fontSize: featured ? 24 : 17,
            height: 1.15,
            color: foreground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.subtitle,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: featured ? 13 : 11,
            color: featured ? foreground : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
    final icon = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: featured ? AppColors.lightGold : accent.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(widget.icon, size: 20, color: foreground),
    );

    return AnimatedScale(
      scale: pressed && !reduceMotion ? 0.98 : 1.0,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: focused ? inkColor : colors.outlineVariant,
            width: focused ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          hoverColor: inkColor.withValues(alpha: 0.08),
          hoverDuration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 120),
          splashFactory: reduceMotion ? NoSplash.splashFactory : null,
          onTap: widget.onTap,
          onHighlightChanged: (value) => setState(() => pressed = value),
          onFocusChange: (value) => setState(() => focused = value),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: featured ? 138 : 104),
            child: Padding(
              padding: EdgeInsets.all(featured ? 16 : 12),
              child: featured
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  icon,
                                  const SizedBox(height: 7),
                                  labels,
                                ],
                              ),
                            ),
                            SizedBox(width: math.min(8.0, width * 0.1)),
                            CustomPaint(
                              size: Size.square(math.min(78.0, width / 3)),
                              painter: const _TableIllustration(),
                            ),
                          ],
                        );
                      },
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [icon, const SizedBox(height: 7), labels],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TableIllustration extends CustomPainter {
  const _TableIllustration();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.shortestSide / 78;
    final paint = Paint()..color = AppColors.lightGold;
    canvas.drawCircle(center, 24 * unit, paint);
    for (int quarter = 0; quarter < 4; quarter++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(quarter * math.pi / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -32 * unit),
            width: 15 * unit,
            height: 9 * unit,
          ),
          Radius.circular(4 * unit),
        ),
        paint,
      );
      canvas.restore();
    }
    paint
      ..color = AppColors.bronze
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * unit;
    canvas.drawCircle(center, 14 * unit, paint);
    paint
      ..color = AppColors.turquoise
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6 * unit, paint);
  }

  @override
  bool shouldRepaint(covariant _TableIllustration oldDelegate) => false;
}
