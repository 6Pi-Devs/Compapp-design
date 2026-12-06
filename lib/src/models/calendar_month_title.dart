import 'package:flutter/foundation.dart';

/// The title of a calendar month grid and the names of its two buttons, as
/// plain data, already localized by the app.
///
/// [title] is the name of the month ("December"), [subtitle] the line under
/// it, such as the year ("2026"), or null. Together they are the heading of
/// the grid. [previousLabel] and [nextLabel] name the round buttons that move
/// to the month before and after ("Previous month", "Next month"): they show
/// only an arrow.
@immutable
class CalendarMonthTitle {
  const new({
    required this.title,
    required this.previousLabel,
    required this.nextLabel,
    this.subtitle,
  }) : assert(title != '', 'A month needs a title'),
       assert(subtitle != '', 'The subtitle is a text or null'),
       assert(previousLabel != '', 'The previous button needs a name'),
       assert(nextLabel != '', 'The next button needs a name');

  final String title;
  final String? subtitle;
  final String previousLabel;
  final String nextLabel;

  @override
  bool operator ==(Object other) =>
      other is CalendarMonthTitle &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.previousLabel == previousLabel &&
      other.nextLabel == nextLabel;

  @override
  int get hashCode => Object.hash(title, subtitle, previousLabel, nextLabel);
}
