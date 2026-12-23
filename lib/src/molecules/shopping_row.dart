import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_tick.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/foundation/list_row_scope.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/shopping_entry_view.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// An entry of the shopping list: a tick, its name with its quantity, a
/// caption that says who added it, and a round button that removes it.
///
/// A tap on the tick, or anywhere else on the row but the delete button,
/// calls [onToggle] with the other value; a press on the row outside those two
/// controls scales it. A null [onToggle] disables the tick, the row tap and
/// the swipe. A ticked entry (bought) has its name struck through in
/// ink-muted, which keeps 4.5:1 on Clay, and the check of the tick says it
/// without colour.
///
/// The whole row is one node for assistive technology: the name, the
/// quantity and the caption, a checked state, a tap that ticks it (with
/// [tickLabel] as the hint of that tap, "Mark as bought") and a custom action
/// named [deleteLabel] that calls [onDelete]. The visible delete button
/// (`AppButton.icon` with the trash glyph, named [deleteLabel]) keeps keyboard
/// focus and activation, and is left out of that node because the custom
/// action already offers it.
///
/// A swipe from the end towards the start (right to left, mirrored in
/// right-to-left text) removes the entry too: it uncovers a calm sunken
/// surface with the trash glyph, never a danger colour, and calls [onDelete]
/// once the row has left. The row is a `Dismissible`, so the app must drop
/// the entry from the list it builds in the same frame as [onDelete]; a
/// dismissed row that is built again is an error. Inside an
/// `AppListTransition` that is enough: the list does not keep a swiped row to
/// fade it out, it only closes the gap around it. There is no swipe while the
/// entry is [ShoppingEntryView.busy] or the tick is disabled.
///
/// While busy the tick shows a spinner, the tick and the row ignore taps, and
/// [busyLabel] is the value of the row's node, in a live region.
///
/// Standing alone in a list the row is Clay (`radius.row`, 26) and at least
/// `AppSizes.rowTall` (72) tall; inside a Clay group (`AppClay`) it paints no
/// surface and its content is at least `AppSizes.row` (64). The texts wrap at
/// large text and are never clamped.
class ShoppingRow extends StatelessWidget {
  const new({
    required this.entry,
    required this.onToggle,
    required this.onDelete,
    required this.tickLabel,
    required this.deleteLabel,
    this.busyLabel,
    super.key,
  }) : assert(tickLabel != '', 'The tick needs a spoken label'),
       assert(deleteLabel != '', 'The delete action needs a spoken label');

  final ShoppingEntryView entry;

  /// Called with the new ticked state. Null disables the tick, the row tap and
  /// the swipe.
  final ValueChanged<bool>? onToggle;
  final VoidCallback onDelete;

  /// What ticking does, the hint of the row's tap ("Mark as bought"). Also the
  /// spoken name of the tick.
  final String tickLabel;

  /// The name of the delete button and of the row's delete action ("Remove
  /// Milk").
  final String deleteLabel;

  /// Announced as the value of the row while the entry is busy ("Saving").
  /// Required (and not empty) while it is.
  final String? busyLabel;

  static const double _gap = AppSpacing.sm + AppSpacing.xs;

  static void _ignore() {}

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final id = entry.id;
    final onToggle = this.onToggle;
    final enabled = onToggle != null;
    final busy = entry.busy;
    final ticked = entry.ticked;
    final quantity = entry.quantity;
    final toggle = enabled && !busy ? () => onToggle(!ticked) : null;
    final textColor = ticked ? scheme.onSurfaceVariant : scheme.onSurface;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            Text(
              entry.name,
              style: AppTypography.label.copyWith(
                color: textColor,
                decoration: ticked ? TextDecoration.lineThrough : null,
                decorationColor: textColor,
              ),
            ),
            if (quantity != null)
              Text(
                quantity,
                style: AppTypography.label.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        Text(
          entry.addedBy,
          style: AppTypography.caption.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );

    final row = ClayRowSurface(
      key: Key('shopping.row.$id'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              ExcludeSemantics(
                child: AppTick(
                  key: Key('shopping.tick.$id'),
                  checked: ticked,
                  onChanged: onToggle,
                  semanticLabel: tickLabel,
                  busy: busy,
                  busyLabel: busyLabel,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: texts),
              const SizedBox(width: _gap),
              ExcludeSemantics(
                child: AppButton.icon(
                  key: Key('shopping.delete.$id'),
                  icon: AppIcons.trash,
                  semanticLabel: deleteLabel,
                  variant: AppButtonVariant.secondary,
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final node = MergeSemantics(
      child: Semantics(
        checked: ticked,
        enabled: enabled,
        value: busy ? busyLabel : null,
        liveRegion: busy,
        onTap: enabled ? toggle ?? _ignore : null,
        onTapHint: tickLabel,
        customSemanticsActions: {
          CustomSemanticsAction(label: deleteLabel): onDelete,
        },
        child: PressFeedback(
          enabled: toggle != null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: toggle,
            child: row,
          ),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('shopping.dismiss.$id'),
      direction: enabled && !busy
          ? DismissDirection.endToStart
          : DismissDirection.none,
      onDismissed: (_) {
        ListRowScope.leftOf(context);
        onDelete();
      },
      background: const _SwipeBackground(),
      child: node,
    );
  }
}

/// What a swipe uncovers: a sunken surface with the trash glyph at the end.
class _SwipeBackground extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: ClayGroupScope.of(context)
              ? null
              : const BorderRadius.all(Radius.circular(AppRadius.row)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppIcon(
              AppIcons.trash,
              size: AppSizes.glyphAction,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
