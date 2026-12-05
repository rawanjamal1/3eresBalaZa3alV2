import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import 'welcome.dart';
import 'theme/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await rive.RiveNative.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'عرس بلا زعل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Alexandria',
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.light(
          primary: AppColors.gold,
          secondary: AppColors.turquoise,
          surface: AppColors.surface,
          error: AppColors.danger,
          onPrimary: AppColors.ivory,
          onSurface: AppColors.ivory,
        ),
      ),
      home: const Welcome(),
    );
  }
}
