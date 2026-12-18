import 'package:flutter/foundation.dart';

/// A cleaning turn of the home, as the calendar draws it.
///
/// Plain immutable data owned by this package. [id] is the stable turn id that
/// widget keys are built from. [title] names the turn ("Kitchen"),
/// [assigneeLine] says whose turn it is ("Irene's turn"), and [lateLabel],
/// when the turn is late, says so in words ("Late since Monday"). All three
/// arrive localized by the app, which owns the dates and the rule of when a
/// turn is late: the design system does no date maths. A late turn never shows
/// who is behind, so the late line takes the place of the assignee line.
@immutable
class TurnView {
  const new({
    required this.id,
    required this.title,
    this.assigneeLine,
    this.lateLabel,
  }) : assert(id != '', 'A turn needs an id'),
       assert(title != '', 'A turn needs a title'),
       assert(assigneeLine != '', 'An assignee line is null or has text'),
       assert(lateLabel != '', 'A late label is null or has text');

  final String id;
  final String title;
  final String? assigneeLine;
  final String? lateLabel;

  bool get late => lateLabel != null;

  @override
  bool operator ==(Object other) =>
      other is TurnView &&
      other.id == id &&
      other.title == title &&
      other.assigneeLine == assigneeLine &&
      other.lateLabel == lateLabel;

  @override
  int get hashCode => Object.hash(id, title, assigneeLine, lateLabel);
}
