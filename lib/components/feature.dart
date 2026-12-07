import 'package:flutter/material.dart';

class Feature extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const Feature({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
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

    return AnimatedScale(
      scale: pressed && !reduceMotion ? 0.98 : 1.0,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Card(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: focused ? colors.primary : colors.outlineVariant,
            width: focused ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          hoverColor: colors.primary.withValues(alpha: 0.08),
          hoverDuration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 120),
          splashFactory: reduceMotion ? NoSplash.splashFactory : null,
          onTap: widget.onTap,
          onHighlightChanged: (value) => setState(() => pressed = value),
          onFocusChange: (value) => setState(() => focused = value),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 30, color: colors.primary),
                const SizedBox(height: 8),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'ElMessiri',
                    fontSize: 17,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
