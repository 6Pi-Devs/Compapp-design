import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/plan_entry_view.dart';
import 'package:compapp_design/src/models/suggested_plan_view.dart';
import 'package:compapp_design/src/molecules/plan_row.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// The suggested plan of the Tasks tab: a heading in the Title style over a
/// Clay card with a [PlanRow] per suggested task, then the line that says how
/// many are picked and the primary button that creates them.
///
/// It takes plain data ([SuggestedPlanView]) and callbacks: [onToggle] gets
/// the id of a ticked or unticked entry and its new value, and [onCreate] is
/// called by the button. The app owns the entries, which are ticked and the
/// count line. A null [onToggle] disables the ticks and a null [onCreate] the
/// button. While `view.busy` the button waits (a spinner, `view.busyLabel` as
/// its spoken value, every activation ignored) and the ticks are disabled.
///
/// For assistive technology it is a container with a heading node, a list
/// whose items are the rows (each one checkable node), the count line in a
/// live region, so a change is announced, and the button.
///
/// It needs a bounded width, grows with large text and mirrors in
/// right-to-left.
class SuggestedPlan extends StatelessWidget {
  const new({
    required this.view,
    required this.onToggle,
    required this.onCreate,
    super.key,
  });

  final SuggestedPlanView view;

  /// Called with the id of an entry and its new ticked state. Null disables
  /// the ticks.
  final void Function(String id, bool ticked)? onToggle;

  /// Called by the create button. Null disables it.
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = view.entries;
    assert(_uniqueIds(entries), 'The ids of the entries are the row keys');
    final onToggle = view.busy ? null : this.onToggle;

    return Semantics(
      key: const Key('plan'),
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Semantics(
            header: true,
            child: Text(
              view.title,
              style: AppTypography.title.copyWith(color: scheme.onSurface),
            ),
          ),
          if (entries.isNotEmpty)
            DecoratedBox(
              key: const Key('plan.card'),
              decoration: ClayDecoration.of(
                context,
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.tile),
                ),
              ),
              child: ClayGroupScope(
                child: Padding(
                  padding: ClayRowSurface.inset,
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.list,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0)
                            SizedBox(
                              height: AppSizes.hairline,
                              child: ColoredBox(color: scheme.outlineVariant),
                            ),
                          _item(entries[i], onToggle),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Semantics(
            liveRegion: true,
            child: Text(
              view.selectedCount,
              key: const Key('plan.selectedCount'),
              style: AppTypography.caption.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          AppButton(
            key: const Key('plan.create'),
            label: view.createLabel,
            onPressed: onCreate,
            loading: view.busy,
            loadingSemanticLabel: view.busyLabel,
          ),
        ],
      ),
    );
  }

  static Widget _item(
    PlanEntryView entry,
    void Function(String id, bool ticked)? onToggle,
  ) => Semantics(
    key: ValueKey('plan.item.${entry.id}'),
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.listItem,
    child: PlanRow(
      entry: entry,
      onToggle: onToggle == null
          ? null
          : (ticked) => onToggle(entry.id, ticked),
    ),
  );

  static bool _uniqueIds(List<PlanEntryView> entries) {
    final ids = [for (final entry in entries) entry.id];
    return ids.length == ids.toSet().length;
  }
}
