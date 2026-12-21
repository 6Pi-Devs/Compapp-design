import 'package:compapp_design/src/models/area_entry_view.dart';
import 'package:flutter/foundation.dart';

/// What the area overview of the Tasks tab draws, as plain data: its
/// [title] (the visible heading, already localized), one entry per area of
/// the home in the app's order, and [unassigned], the row of the tasks without
/// an area, drawn last and without a freshness bar (null leaves it out).
///
/// There is at least one row, and the ids of the areas are unique: they are
/// the keys of the rows. The row of [unassigned] is always keyed
/// `area.row.unassigned`, so no area may have the id `unassigned`. The
/// overview asserts all of it in debug builds.
@immutable
class AreaOverviewView {
  const new({required this.title, required this.areas, this.unassigned})
    : assert(title != '', 'The overview needs a heading');

  final String title;
  final List<AreaEntryView> areas;
  final AreaEntryView? unassigned;

  @override
  bool operator ==(Object other) =>
      other is AreaOverviewView &&
      other.title == title &&
      listEquals(other.areas, areas) &&
      other.unassigned == unassigned;

  @override
  int get hashCode => Object.hash(title, Object.hashAll(areas), unassigned);
}
