import 'package:compapp_design/src/atoms/app_freshness_bar.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/area_entry_view.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// An area of the home in the overview of the Tasks tab: its title, the line
/// that says when it was last cleaned, and an `AppFreshnessBar` under them.
///
/// The bar shows `area.ageDays`, which the app counts in the home's time
/// zone, and is left out when it is null (never cleaned, or the tasks without
/// an area). The caption says the age, so the bar is never the only cue and
/// adds nothing to semantics. It stays calm: mint until stale, then ember,
/// never a danger colour.
///
/// The row is not interactive. It is one node for assistive technology, the
/// title and the caption ("Kitchen, Cleaned 3 days ago").
///
/// Standing alone in a list the row is Clay (`radius.row`, 26); inside a Clay
/// group it paints no surface. Its content is at least `AppSizes.row` (64)
/// tall, and the texts wrap at large text and are never clamped.
class AreaRow extends StatelessWidget {
  const new({required this.area, super.key});

  final AreaEntryView area;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ageDays = area.ageDays;

    return ClayRowSurface(
      key: Key('area.row.${area.id}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  area.title,
                  style: AppTypography.label.copyWith(color: scheme.onSurface),
                ),
                Text(
                  area.lastCleaned,
                  style: AppTypography.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (ageDays != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppFreshnessBar(ageDays: ageDays, semanticLabel: null),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
