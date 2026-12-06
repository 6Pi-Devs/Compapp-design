import 'package:compapp_design/src/models/calendar_event_kind.dart';
import 'package:flutter/foundation.dart';

/// One day of a calendar month grid, as plain data.
///
/// [date] is the all-day date as `YYYY-MM-DD` in the home's time zone, a
/// string and never a `DateTime`: the design system does no date maths. It is
/// the key of the day. [dayNumber] is the visible number of the cell ("14").
/// [semanticLabel] is the spoken name of the day, built by the app: the date,
/// whether it is today, how many events it has and what they are ("Saturday
/// 12 December, 2 events. Irene stays over. Luis is away"). It must contain
/// [dayNumber] (WCAG 2.5.3, label in name), because the day is a button and it
/// is all assistive technology hears of the cell: the markers drawn under the
/// number add colour only.
///
/// [inMonth] is false for a day of the weeks around the month (the days that
/// fill the first and the last week): it is drawn muted, and still tappable.
/// [eventKinds] has one entry per event that covers the day, in display
/// order: its length is the count of the events of the day and its values
/// their kinds. The grid draws one marker per kind.
@immutable
class CalendarMonthDay {
  const new({
    required this.date,
    required this.dayNumber,
    required this.semanticLabel,
    this.inMonth = true,
    this.eventKinds = const [],
  }) : assert(date != '', 'A day needs a date'),
       assert(dayNumber != '', 'A day needs a number'),
       assert(semanticLabel != '', 'A day needs a spoken label');

  final String date;
  final String dayNumber;
  final String semanticLabel;
  final bool inMonth;
  final List<CalendarEventKind> eventKinds;

  @override
  bool operator ==(Object other) =>
      other is CalendarMonthDay &&
      other.date == date &&
      other.dayNumber == dayNumber &&
      other.semanticLabel == semanticLabel &&
      other.inMonth == inMonth &&
      listEquals(other.eventKinds, eventKinds);

  @override
  int get hashCode => Object.hash(
    date,
    dayNumber,
    semanticLabel,
    inMonth,
    Object.hashAll(eventKinds),
  );
}
