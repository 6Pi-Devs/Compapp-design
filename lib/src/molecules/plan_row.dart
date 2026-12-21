import 'package:compapp_design/src/atoms/app_tick.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/plan_entry_view.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A suggested task of the plan of the Tasks tab: a tick, its title and an
/// optional caption.
///
/// The tick calls [onToggle] with the other value; a null [onToggle] disables
/// it. A ticked entry is picked, not done, so its text stays in ink and the
/// check of the tick is the cue.
///
/// The whole row is one node for assistive technology: the title and the
/// caption, a checked state, and a tap that ticks it, with the entry's
/// `tickLabel` as the hint of that tap.
///
/// Standing alone in a list the row is Clay (`radius.row`, 26); inside a Clay
/// group it paints no surface. Its content is at least `AppSizes.row` (64)
/// tall, and the texts wrap at large text and are never clamped.
class PlanRow extends StatelessWidget {
  const new({required this.entry, required this.onToggle, super.key});

  final PlanEntryView entry;

  /// Called with the new ticked state. Null disables the tick.
  final ValueChanged<bool>? onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final id = entry.id;
    final onToggle = this.onToggle;
    final ticked = entry.ticked;
    final caption = entry.caption;

    final row = ClayRowSurface(
      key: Key('plan.row.$id'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              ExcludeSemantics(
                child: AppTick(
                  key: Key('plan.tick.$id'),
                  checked: ticked,
                  onChanged: onToggle,
                  semanticLabel: entry.tickLabel,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.title,
                      style: AppTypography.label.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    if (caption != null)
                      Text(
                        caption,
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
    );

    // Assistive technology gets one checkable node whose tap ticks it. On
    // screen only the tick is the target, so the row paints no touch feedback
    // of its own.
    return MergeSemantics(
      child: Semantics(
        checked: ticked,
        enabled: onToggle != null,
        onTap: onToggle == null ? null : () => onToggle(!ticked),
        onTapHint: entry.tickLabel,
        child: row,
      ),
    );
  }
}
