import 'package:flutter/material.dart';

import '../../../core/theme/astryx_motion.dart';

/// Modern staggered entrance animation for onboarding page content.
///
/// Renders a [Column] whose children cascade in with a fade + gentle rise,
/// each offset by [stepDelay] from the previous one. The controller is finite
/// and always completes, so `pumpAndSettle` in widget tests remains stable.
///
/// The stagger restarts whenever the page is rebuilt with a new [pageKey]
/// (each onboarding step mounts a fresh state, so the cascade replays on
/// every page change).
class OnboardingStagger extends StatefulWidget {
  const OnboardingStagger({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.stepDelay = const Duration(milliseconds: 60),
    this.totalDuration = AstryxMotion.mediumMax,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final Duration stepDelay;
  final Duration totalDuration;

  @override
  State<OnboardingStagger> createState() => _OnboardingStaggerState();
}

class _OnboardingStaggerState extends State<OnboardingStagger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.totalDuration);
    _animation = CurvedAnimation(parent: _controller, curve: AstryxMotion.easeEntrance);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stepFraction =
        widget.stepDelay.inMilliseconds / widget.totalDuration.inMilliseconds;

    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      mainAxisAlignment: widget.mainAxisAlignment,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _StaggeredItem(
            animation: _animation,
            intervalStart: (i * stepFraction).clamp(0.0, 1.0),
            intervalEnd: ((i * stepFraction) + (1 - stepFraction))
                .clamp(0.0, 1.0)
                .clamp(0.0, 1.0),
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _StaggeredItem extends StatelessWidget {
  const _StaggeredItem({
    required this.animation,
    required this.intervalStart,
    required this.intervalEnd,
    required this.child,
  });

  final Animation<double> animation;
  final double intervalStart;
  final double intervalEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final interval = Interval(
      intervalStart.clamp(0.0, 1.0),
      intervalEnd.clamp(0.0, 1.0),
      curve: AstryxMotion.easeEntrance,
    );
    final opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: animation, curve: interval),
    );
    final offset = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: interval));

    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(position: offset, child: child),
    );
  }
}
