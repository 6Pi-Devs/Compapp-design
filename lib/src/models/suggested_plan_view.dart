import 'package:compapp_design/src/models/plan_entry_view.dart';
import 'package:flutter/foundation.dart';

/// What the suggested plan of the Tasks tab draws, as plain data: its
/// [title] (the visible heading), the suggested [entries] in the app's order,
/// [selectedCount] (the line under them, "2 of 4 selected", already worded by
/// the app), and [createLabel], the visible label of the button that creates
/// the ticked tasks. Every string is the app's, already localized.
///
/// While [busy] the creation is being saved: the button waits and the entries
/// cannot be ticked, and [busyLabel] ("Creating") is the spoken value of the
/// button, required then. The ids of the entries are unique: they are the
/// keys of the rows.
@immutable
class SuggestedPlanView {
  const new({
    required this.title,
    required this.entries,
    required this.selectedCount,
    required this.createLabel,
    this.busy = false,
    this.busyLabel,
  }) : assert(title != '', 'The plan needs a heading'),
       assert(createLabel != '', 'The create button needs a label'),
       assert(
         !busy || (busyLabel != null && busyLabel != ''),
         'A busy plan needs a spoken label for its busy state',
       );

  final String title;
  final List<PlanEntryView> entries;
  final String selectedCount;
  final String createLabel;
  final bool busy;
  final String? busyLabel;

  @override
  bool operator ==(Object other) =>
      other is SuggestedPlanView &&
      other.title == title &&
      listEquals(other.entries, entries) &&
      other.selectedCount == selectedCount &&
      other.createLabel == createLabel &&
      other.busy == busy &&
      other.busyLabel == busyLabel;

  @override
  int get hashCode => Object.hash(
    title,
    Object.hashAll(entries),
    selectedCount,
    createLabel,
    busy,
    busyLabel,
  );
}
