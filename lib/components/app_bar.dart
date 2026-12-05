import 'package:flutter/material.dart';

class MyAppBar extends AppBar {
  MyAppBar({
    super.key,
    required String text,
    super.primary = true,
    super.actions,
  }) : super(title: Text(text));
}
