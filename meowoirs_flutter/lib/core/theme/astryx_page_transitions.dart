import 'package:flutter/material.dart';

import 'astryx_motion.dart';

/// App-wide page transition aligned with the Astryx motion system.
///
/// Incoming pages fade in with a subtle rise and micro-scale, using the
/// Astryx entrance easing (cubic-bezier(0.24, 1, 0.4, 1)) and the medium
/// duration band. Outgoing pages fade with the exit easing, keeping forward
/// navigation feeling decisive and back navigation snappy.
class AstryxPageTransitions extends PageTransitionsBuilder {
  const AstryxPageTransitions({this.variant = AstryxTransitionVariant.slide});

  final AstryxTransitionVariant variant;

  /// Shared const instance used by both app themes.
  static const AstryxPageTransitions builder = AstryxPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (animation.status == AnimationStatus.reverse) {
      // Popping: quick, gentle exit without movement.
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: AstryxMotion.easeExit,
        ),
        child: child,
      );
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: AstryxMotion.easeEntrance,
    );

    return switch (variant) {
      AstryxTransitionVariant.fade => FadeTransition(opacity: curved, child: child),
      AstryxTransitionVariant.slide => FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
      AstryxTransitionVariant.scale => FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          child: child,
        ),
      ),
    };
  }
}

enum AstryxTransitionVariant { fade, slide, scale }
