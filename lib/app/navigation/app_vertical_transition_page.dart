import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

class AppVerticalTransitionPage extends CustomTransitionPage<void> {
  AppVerticalTransitionPage({
    required super.child,
    super.key,
  }) : super(
         transitionDuration: const Duration(milliseconds: 300),
         reverseTransitionDuration: const Duration(milliseconds: 300),
         transitionsBuilder: (context, animation, _, child) {
           return SlideTransition(
             position: animation.drive(
               Tween(
                 begin: const Offset(0, 1),
                 end: Offset.zero,
               ).chain(
                 CurveTween(curve: Curves.easeInOut),
               ),
             ),
             child: child,
           );
         },
       );
}