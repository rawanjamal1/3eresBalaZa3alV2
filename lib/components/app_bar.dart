import 'package:flutter/material.dart';
import '../theme/colors.dart';

class MyAppBar extends AppBar {
  MyAppBar({super.key, required String text, super.primary = true})
    : super(
        title: Text(text),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.gold,
      );
}
