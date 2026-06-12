import 'package:flutter/material.dart';

Future<T?> pushSolariumPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(SolariumPageRoute<T>(page: page));
}

class SolariumPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SolariumPageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.05);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: curve)),
            child: SlideTransition(position: offsetAnimation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
      );
}
