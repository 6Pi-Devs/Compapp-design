import 'package:compapp_design/src/atoms/app_reveal.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:compapp_design/src/models/area_entry_view.dart';
import 'package:compapp_design/src/models/area_overview_view.dart';
import 'package:compapp_design/src/molecules/area_row.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// The overview of the areas of the home on the Tasks tab: a heading in the
/// Title style over a Clay card with an [AreaRow] per area, in the order of
/// `view.areas`, and the row of the tasks without an area last, keyed
/// `area.row.unassigned` ([unassignedId]) and drawn without a freshness bar.
///
/// It is read only: the app owns the areas, their order, the dates and the
/// words. For assistive technology it is a container with a heading node,
/// then a list whose items are the rows, each one node.
///
/// It needs a bounded width, grows with large text and mirrors in
/// right-to-left. Its one motion is the row of the tasks without an area, which
/// opens and closes through [AppReveal] when it comes or goes.
class AreaOverview extends StatelessWidget {
  const new({required this.view, super.key});

  final AreaOverviewView view;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unassigned = view.unassigned;
    assert(
      view.areas.isNotEmpty || unassigned != null,
      'The overview needs at least one row',
    );
    assert(
      _uniqueIds(view),
      'The ids of the areas are the row keys: unique, and never '
      '"$unassignedId"',
    );

    final hairline = SizedBox(
      height: AppSizes.hairline,
      child: ColoredBox(color: scheme.outlineVariant),
    );

    return Semantics(
      key: const Key('area.overview'),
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
          DecoratedBox(
            key: const Key('area.card'),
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
                      for (var i = 0; i < view.areas.length; i++) ...[
                        if (i > 0) hairline,
                        _item(view.areas[i]),
                      ],
                      AppReveal(
                        // Keeps its state when areas come or go above it.
                        key: const ValueKey(#unassigned),
                        child: unassigned == null
                            ? null
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (view.areas.isNotEmpty) hairline,
                                  _item(
                                    AreaEntryView(
                                      id: unassignedId,
                                      title: unassigned.title,
                                      lastCleaned: unassigned.lastCleaned,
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
          ),
        ],
      ),
    );
  }

  /// The id the row of the tasks without an area is keyed by
  /// (`area.row.unassigned`), whatever its id in the view. No area may use it.
  static const unassignedId = 'unassigned';

  static Widget _item(AreaEntryView area) => Semantics(
    key: ValueKey('area.item.${area.id}'),
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.listItem,
    child: AreaRow(area: area),
  );

  static bool _uniqueIds(AreaOverviewView view) {
    final ids = [for (final area in view.areas) area.id];
    return ids.length == ids.toSet().length && !ids.contains(unassignedId);
  }
}
