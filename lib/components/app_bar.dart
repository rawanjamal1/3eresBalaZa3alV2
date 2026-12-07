import 'package:flutter/material.dart';
import 'theme_switch.dart';

class MyAppBar extends AppBar {
  MyAppBar({
    super.key,
    required String text,
    super.primary = true,
    List<Widget>? actions,
  }) : super(title: Text(text), actions: actions ?? const [ThemeSwitch()]);
}
