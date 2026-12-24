import 'package:flutter/material.dart';

/// Shared-axis style transition: incoming page fades + slides in while the
/// outgoing page drifts back slightly. Feels like the big consumer apps.
class AppRoutes {
  static Route<T> push<T>(Widget page) => PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (context, animation, secondary, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final out = CurvedAnimation(parent: secondary, curve: Curves.easeInOut);
          return SlideTransition(
            position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.06, 0)).animate(out),
            child: FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0.09, 0), end: Offset.zero)
                    .animate(curved),
                child: child,
              ),
            ),
          );
        },
      );

  /// Slide-up + fade, used for modal-feeling screens (e.g. SOS, AI).
  static Route<T> rise<T>(Widget page) => PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (context, animation, secondary, child) {
          final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutQuart);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(curved),
              child: child,
            ),
          );
        },
      );

  /// Cross-fade + gentle scale, used between auth and the main app.
  static Route<T> fade<T>(Widget page) => PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (context, animation, secondary, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        ),
      );
}
