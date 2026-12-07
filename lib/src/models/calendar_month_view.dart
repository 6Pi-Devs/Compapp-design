import 'package:compapp_design/src/models/calendar_month_day.dart';
import 'package:compapp_design/src/models/calendar_month_ribbon.dart';
import 'package:compapp_design/src/models/calendar_month_title.dart';
import 'package:flutter/foundation.dart';

/// What a calendar month grid draws, as plain data.
///
/// [weekdays] are the seven narrow labels of the header, in display order
/// ("M", "T", ...), already localized: the app picks the first day of the
/// week. [days] are whole weeks in order, starting on that day, so their
/// number is a multiple of seven, and their dates are unique. [ribbons] are
/// the events drawn in the bands of the weeks, finished by the app: grouped
/// by week, clipped to it and given a lane each (see [CalendarMonthRibbon]).
/// [today] and [selected] are `YYYY-MM-DD` strings like
/// the dates of the days, `null` when none of the days is today or selected.
/// [title] is the name of the month over the card with the names of its
/// previous and next buttons, or null for a grid without them (the screen
/// shows the month elsewhere).
///
/// A const constructor cannot read the length of a list, so `CalendarMonth`
/// asserts the seven weekdays, the whole weeks and ribbons that never overlap
/// in a lane.
@immutable
class CalendarMonthView {
  const new({
    required this.weekdays,
    required this.days,
    this.ribbons = const [],
    this.today,
    this.selected,
    this.title,
  }) : assert(today != '', 'Today is a date or null'),
       assert(selected != '', 'The selected day is a date or null');

  final List<String> weekdays;
  final List<CalendarMonthDay> days;
  final List<CalendarMonthRibbon> ribbons;
  final String? today;
  final String? selected;
  final CalendarMonthTitle? title;

  @override
  bool operator ==(Object other) =>
      other is CalendarMonthView &&
      listEquals(other.weekdays, weekdays) &&
      listEquals(other.days, days) &&
      listEquals(other.ribbons, ribbons) &&
      other.today == today &&
      other.selected == selected &&
      other.title == title;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(weekdays),
    Object.hashAll(days),
    Object.hashAll(ribbons),
    today,
    selected,
    title,
  );
}
