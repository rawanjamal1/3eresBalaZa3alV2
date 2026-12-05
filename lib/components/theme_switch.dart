import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeSwitcher.withTheme(
      builder: (context, switcher, theme) {
        final isDark = theme.brightness == Brightness.dark;

        return IconButton(
          tooltip: 'Change theme',
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: theme.colorScheme.onSurface,
          ),
          onPressed: () async {
            switcher.changeTheme(
              theme: isDark ? AppTheme.light : AppTheme.dark,
            );

            final prefs = await SharedPreferences.getInstance();

            await prefs.setBool('isDark', !isDark);
          },
        );
      },
    );
  }
}
