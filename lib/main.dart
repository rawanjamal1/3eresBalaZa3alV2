import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;

  runApp(MyApp(isDark: isDark));
}

class MyApp extends StatelessWidget {
  final bool isDark;

  const MyApp({super.key, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return ThemeProvider(
      initTheme: isDark ? AppTheme.dark : AppTheme.light,
      builder: (context, theme) {
        return MaterialApp(
          title: 'عرس بلا زعل',
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const Welcome(),
        );
      },
    );
  }
}
