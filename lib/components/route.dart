import 'package:flutter/material.dart';

class InstantRoute<T> extends PageRouteBuilder<T> {
  InstantRoute(Widget page)
    : super(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) {
          return page;
        },
      );
}
