import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_freshness_bar.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/task_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A recurring task on one line: its tile, its title, a [subtitle] (who did
/// it last and when, "Carlos · 3 days ago") and a round button to log it
/// again.
///
/// The tile is the glyph of `task.icon` in a 48 circle, ringed by how fresh
/// the task is: the ring fills the share of `AppFreshness.fromAgeDays` of
/// `task.ageDays`, which the app counts in the home's time zone, clockwise
/// from the top as a clock face does in either reading direction. It is mint
/// until the task is stale, then ember, as `AppFreshnessBar`. The subtitle is
/// what says the age, so the ring is never the only cue and is left out of
/// semantics. It is calm on purpose: the ring never turns red and the row
/// never says who is behind. The subtitle may say who did the task last, never
/// who has not.
///
/// The title and the subtitle are one node ("Clean the kitchen, Carlos, 3 days
/// ago"). The log button is a round secondary `AppButton.icon` with a check,
/// 48 wide, named by [logAgainSemanticLabel] ("Log Clean the kitchen
/// again"), with keyboard focus and the press of every control. The row itself
/// is not tappable.
///
/// Standing alone in a list, the row is Clay (`radius.row`, 26) with 12 of
/// padding at its sides and is at least `AppSizes.rowTall` (72) tall; inside a
/// Clay group (`AppClay`) it paints no surface and its content is at least
/// `AppSizes.row` (64). It grows with large text: the title and the subtitle
/// wrap and the tile and the button keep their size. It needs a bounded width
/// and mirrors in right-to-left, with the tile at the right and the button at
/// the left.
class TaskRow extends StatelessWidget {
  const new({
    required this.task,
    required this.subtitle,
    required this.logAgainSemanticLabel,
    required this.onLogAgain,
    super.key,
  }) : assert(
         logAgainSemanticLabel != '',
         'The log button needs a spoken label',
       );

  final TaskView task;
  final String subtitle;
  final String logAgainSemanticLabel;
  final VoidCallback onLogAgain;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ClayRowSurface(
      key: Key('task.${task.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              _FreshnessTile(task: task),
              const SizedBox(width: _gap),
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        task.title,
                        style: AppTypography.label.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: _gap),
              AppButton.icon(
                key: Key('task.${task.id}.logAgain'),
                icon: AppIcons.check,
                semanticLabel: logAgainSemanticLabel,
                variant: AppButtonVariant.secondary,
                onPressed: onLogAgain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The glyph of the task in a clay circle, ringed by its freshness.
class _FreshnessTile extends StatelessWidget {
  const new({required this.task});

  final TaskView task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final freshness = AppFreshness.fromAgeDays(task.ageDays);

    return ExcludeSemantics(
      child: CustomPaint(
        painter: _FreshnessRingPainter(
          fill: freshness.fill,
          arc: freshness == AppFreshness.stale
              ? colors.emberInk
              : colors.mintInk,
          track: scheme.surfaceContainerHigh,
          face: scheme.surfaceContainerLowest,
        ),
        child: SizedBox.square(
          dimension: AppSizes.rowTile,
          child: Center(
            child: AppIcon(
              task.icon,
              size: AppSizes.glyphAction,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// A clay face with a track and an arc of [fill] of the circle, clockwise
/// from the top, both `AppSizes.ringStroke` wide inside the edge.
class _FreshnessRingPainter extends CustomPainter {
  const new({
    required this.fill,
    required this.arc,
    required this.track,
    required this.face,
  });

  final double fill;
  final Color arc;
  final Color track;
  final Color face;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppSizes.ringStroke;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke / 2;
    canvas
      ..drawCircle(center, radius, Paint()..color = face)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = track
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * fill,
        false,
        Paint()
          ..color = arc
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_FreshnessRingPainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.arc != arc ||
      oldDelegate.track != track ||
      oldDelegate.face != face;
}
