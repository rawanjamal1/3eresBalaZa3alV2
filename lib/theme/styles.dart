import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const heading = TextStyle(
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w500,
    fontSize: 32,
    color: AppColors.ivory,
  );

  static const sectionTitle = TextStyle(
    fontFamily: 'ElMessiri',
    fontWeight: FontWeight.w500,
    fontSize: 25,
    color: AppColors.gold,
  );

  static const body = TextStyle(color: AppColors.ivory);

  static const goldText = TextStyle(color: AppColors.gold);

  static const mutedText = TextStyle(color: AppColors.muted);

  static const button = TextStyle(fontWeight: FontWeight.w600);

  static const caption = TextStyle(color: AppColors.muted, fontSize: 12);
}
