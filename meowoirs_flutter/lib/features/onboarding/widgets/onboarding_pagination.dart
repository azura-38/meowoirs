import 'package:flutter/material.dart';
import '../../../core/theme/astryx_motion.dart';
import '../../../core/theme/meowoirs_theme.dart';

/// Modern 4-dot editorial pagination indicator with morphing pill shapes.
///
/// The active dot stretches into an elongated pill with a soft accent glow,
/// passed dots fade to a translucent accent, and upcoming dots stay neutral.
/// All animations are finite so `pumpAndSettle` remains stable in tests.
class OnboardingPagination extends StatelessWidget {
  const OnboardingPagination({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final colors = context.meowoirsColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final step = index + 1;
        final isSelected = step == currentStep;
        final isPassed = step < currentStep;

        return AnimatedScale(
          duration: AstryxMotion.fastMax,
          curve: Curves.easeOutBack,
          scale: isSelected ? 1.12 : 1.0,
          child: AnimatedContainer(
            duration: AstryxMotion.fastMax,
            curve: AstryxMotion.easeMove,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            height: 8,
            width: isSelected ? 28 : 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: isSelected
                  ? colors.orange
                  : isPassed
                        ? colors.orange.withValues(alpha: 0.45)
                        : colors.cardBorder,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: colors.orange.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}
