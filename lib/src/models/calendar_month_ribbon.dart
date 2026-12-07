import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:flutter/foundation.dart';

/// One event drawn in the band of a week of a calendar month grid, as
/// finished data: the app groups its events by week, clips each to the week
/// and assigns its lane, and the grid only paints.
///
/// [week] is the index of the week row (0 for the first week of
/// `CalendarMonthView.days`). [start] and [end] are the first and the last
/// column it covers in that week, 0 to 6 in display order (0 is the first day
/// of the week, at the left, or at the right in right-to-left). [lane] is the
/// row of the band it sits in, 0 at the top: two ribbons of a week in the same
/// lane never share a column. Only the first `CalendarMonth.ribbonLanes`
/// lanes are drawn; the spoken label of each day and the list under the grid
/// carry the rest.
///
/// An absence is a ribbon in the light of the member away, [joinOrder] being
/// their join order (`AppColors.lightAt`). Any other [kind] is drawn in the
/// colour of its kind: a dot when it is a one-day event (one column that
/// continues on neither side), else a ribbon. [joinOrder] is set for an
/// absence and only for one.
///
/// [continuesBefore] says the event started before the day of [start] (in an
/// earlier week), [continuesAfter] that it goes on after the day of [end]:
/// that end is flat and runs to the edge of its column, so an event across a
/// week break reads as one range. Only the ends where the event really starts
/// and ends are rounded.
@immutable
class CalendarMonthRibbon {
  const new({
    required this.week,
    required this.start,
    required this.end,
    required this.lane,
    required this.kind,
    this.joinOrder,
    this.continuesBefore = false,
    this.continuesAfter = false,
  }) : assert(week >= 0, 'The week is an index of a week row'),
       assert(
         0 <= start && start <= end && end <= 6,
         'A ribbon covers columns 0 to 6, start first',
       ),
       assert(lane >= 0, 'The lane is an index from the top of the band'),
       assert(
         (kind == CalendarEventKind.absence) == (joinOrder != null),
         'An absence has the join order of the member away, and only it',
       );

  final int week;
  final int start;
  final int end;
  final int lane;
  final CalendarEventKind kind;
  final int? joinOrder;
  final bool continuesBefore;
  final bool continuesAfter;

  @override
  bool operator ==(Object other) =>
      other is CalendarMonthRibbon &&
      other.week == week &&
      other.start == start &&
      other.end == end &&
      other.lane == lane &&
      other.kind == kind &&
      other.joinOrder == joinOrder &&
      other.continuesBefore == continuesBefore &&
      other.continuesAfter == continuesAfter;

  @override
  int get hashCode => Object.hash(
    week,
    start,
    end,
    lane,
    kind,
    joinOrder,
    continuesBefore,
    continuesAfter,
  );
}
