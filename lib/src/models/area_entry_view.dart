import 'package:flutter/foundation.dart';

/// An area of the home (a room, or the tasks without one) in the overview of
/// the Tasks tab, as the design system draws it.
///
/// Plain immutable data owned by this package. [id] is the stable id that
/// widget keys are built from. [title] ("Kitchen") and [lastCleaned]
/// ("Cleaned 3 days ago", "Never cleaned") are the texts to show, already
/// worded and localized by the app. [ageDays] is the number of calendar days
/// since the area was last cleaned, counted by the app in the home's time
/// zone; null when it never was, which draws no freshness bar. The design
/// system does no date maths.
@immutable
class AreaEntryView {
  const new({
    required this.id,
    required this.title,
    required this.lastCleaned,
    this.ageDays,
  }) : assert(id != '', 'An area needs an id for its keys'),
       assert(title != '', 'An area needs a title to show'),
       assert(ageDays == null || ageDays >= 0, 'An age is never negative');

  final String id;
  final String title;
  final String lastCleaned;
  final int? ageDays;

  @override
  bool operator ==(Object other) =>
      other is AreaEntryView &&
      other.id == id &&
      other.title == title &&
      other.lastCleaned == lastCleaned &&
      other.ageDays == ageDays;

  @override
  int get hashCode => Object.hash(id, title, lastCleaned, ageDays);
}
