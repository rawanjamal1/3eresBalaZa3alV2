import 'package:flutter/material.dart';
import 'theme_switch.dart';

class MyAppBar extends AppBar {
  MyAppBar({
    super.key,
    required String text,
    super.primary = true,
    List<Widget>? actions,
  }) : super(
         title: Text(text),
         // AppBar lays out non-flex actions at their natural width.
         actions: [
           for (final action in actions ?? const [ThemeSwitch()])
             Flexible(child: action),
         ],
       );
}
