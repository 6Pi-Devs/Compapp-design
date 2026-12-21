import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A row of equal segments that shows where a person is in a flow of steps,
/// such as the onboarding: the segments up to and including [step] are iris
/// (`colorScheme.primary`), the rest the sunken track
/// (`colorScheme.surfaceContainerHigh`, as in `AppFreshnessBar`).
///
/// [step] is 1-based and must be within 1 to [stepCount]: an out-of-range step
/// fails an assert in debug and is never clamped. It fills the width it is
/// given, inset by `AppSpacing.xs` on both sides, each segment taking an equal
/// share with a gap of `AppSizes.stepSegment` between them, and keeps its
/// height at every text scale. It follows the reading direction.
///
/// It is informational and never the only cue: the screen names the step in
/// its own text. [semanticLabel] ("Step 2 of 4") names it as one node whose
/// value is `step/stepCount`. Flutter has no progress bar role, so that value
/// is what a screen reader gets in place of a role.
class AppStepProgress extends StatelessWidget {
  const new({
    required this.step,
    required this.stepCount,
    required this.semanticLabel,
    super.key,
  }) : assert(semanticLabel != '', 'The step progress needs a spoken label'),
       assert(stepCount > 0, 'There is at least one step'),
       assert(
         step >= 1 && step <= stepCount,
         'The step is 1-based and at most the step count',
       );

  /// The current step, from 1 to [stepCount].
  final int step;
  final int stepCount;
  final String semanticLabel;

  static const _segmentRadius = BorderRadius.all(
    Radius.circular(AppSizes.stepSegment / 2),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: semanticLabel,
      value: '$step/$stepCount',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Row(
          spacing: AppSizes.stepSegment,
          children: [
            for (var i = 1; i <= stepCount; i++)
              Expanded(
                child: SizedBox(
                  height: AppSizes.stepSegment,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i <= step
                          ? scheme.primary
                          : scheme.surfaceContainerHigh,
                      borderRadius: _segmentRadius,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
