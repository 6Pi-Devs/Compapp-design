import 'package:flutter/foundation.dart';

/// A suggested task of the plan of the Tasks tab, as the design system draws
/// it.
///
/// Plain immutable data owned by this package. [id] is the stable id that
/// widget keys are built from. [title] ("Clean the kitchen") and [caption]
/// (the area or how often, "Kitchen · weekly", null when there is none) are
/// the texts to show, already worded and localized by the app. [tickLabel] is
/// what ticking the entry does, spoken as the hint of the row's tap ("Add
/// Clean the kitchen to the plan"), so it can name the task. [ticked] says
/// the entry is picked.
@immutable
class PlanEntryView {
  const new({
    required this.id,
    required this.title,
    required this.tickLabel,
    this.caption,
    this.ticked = false,
  }) : assert(id != '', 'An entry needs an id for its keys'),
       assert(title != '', 'An entry needs a title to show'),
       assert(tickLabel != '', 'The tick needs a spoken label');

  final String id;
  final String title;
  final String? caption;
  final String tickLabel;
  final bool ticked;

  @override
  bool operator ==(Object other) =>
      other is PlanEntryView &&
      other.id == id &&
      other.title == title &&
      other.caption == caption &&
      other.tickLabel == tickLabel &&
      other.ticked == ticked;

  @override
  int get hashCode => Object.hash(id, title, caption, tickLabel, ticked);
}
