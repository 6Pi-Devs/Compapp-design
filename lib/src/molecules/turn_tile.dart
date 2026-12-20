import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/turn_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A cleaning turn in the day lens of the calendar: the tasks glyph in a 48
/// rounded square (`AppSizes.rowTile`), the title and one line under it, on a
/// Clay row when it stands alone and flat inside a Clay group, as the event
/// tile of `EventRibbon` is. The rounded square and the glyph tell a turn from
/// an event (a circle), never the colour alone.
///
/// The line under the title is [TurnView.assigneeLine] when there is one. A
/// late turn swaps its iris-soft square for ember-soft and shows a clock with
/// [TurnView.lateLabel] in place of the assignee line, so it never shows who
/// is behind.
///
/// The tile is not interactive. It is one node named by [semanticLabel],
/// which replaces the visible text for assistive technology. It is at least
/// `AppSizes.row` tall, wraps its text and grows with large text.
class TurnTile extends StatelessWidget {
  const new({required this.turn, required this.semanticLabel, super.key})
    : assert(semanticLabel != '', 'The tile needs a spoken label');

  final TurnView turn;

  /// The spoken description of the turn, with its state.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final lateLabel = turn.lateLabel;
    final assigneeLine = turn.assigneeLine;
    return Semantics(
      key: Key('turn.${turn.id}'),
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: ClayRowSurface(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.row),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox.square(
                  key: Key('turn.tile.${turn.id}'),
                  dimension: AppSizes.rowTile,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: turn.late
                          ? colors.emberSoft
                          : scheme.primaryContainer,
                      borderRadius: AppRadius.pebble(AppSizes.rowTile),
                    ),
                    child: Center(
                      child: AppIcon(
                        AppIcons.tasks,
                        size: AppSizes.glyphNav,
                        color: turn.late ? colors.emberInk : colors.irisDeep,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        turn.title,
                        style: AppTypography.label.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      if (lateLabel != null)
                        Row(
                          spacing: AppSpacing.xs,
                          children: [
                            AppIcon(
                              AppIcons.clock,
                              size: AppSizes.glyphMd,
                              color: colors.emberInk,
                            ),
                            Flexible(
                              child: Text(
                                lateLabel,
                                style: AppTypography.caption.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (assigneeLine != null)
                        Text(
                          assigneeLine,
                          style: AppTypography.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
