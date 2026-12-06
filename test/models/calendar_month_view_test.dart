import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarMonthDay _day({
  String date = '2026-11-02',
  String dayNumber = '2',
  String label = 'Monday 2 November',
  bool inMonth = true,
  List<CalendarEventKind> eventKinds = const [],
}) => CalendarMonthDay(
  date: date,
  dayNumber: dayNumber,
  semanticLabel: label,
  inMonth: inMonth,
  eventKinds: eventKinds,
);

const List<CalendarEventKind> _visit = [CalendarEventKind.visit];

CalendarMonthView _view({
  List<String> weekdays = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
  List<CalendarMonthDay>? days,
  String? today = '2026-11-02',
  String? selected,
  CalendarMonthTitle? title,
}) => CalendarMonthView(
  weekdays: weekdays,
  days: days ?? [_day(eventKinds: _visit)],
  today: today,
  selected: selected,
  title: title,
);

CalendarMonthTitle _title({
  String title = 'December',
  String? subtitle = '2026',
  String previousLabel = 'Previous month',
  String nextLabel = 'Next month',
}) => CalendarMonthTitle(
  title: title,
  subtitle: subtitle,
  previousLabel: previousLabel,
  nextLabel: nextLabel,
);

void main() {
  group('CalendarMonthDay', () {
    test('is in the month with no events by default', () {
      final day = _day();
      expect(day.inMonth, isTrue);
      expect(day.eventKinds, isEmpty);
    });

    test('two days with the same data are equal and hash alike', () {
      expect(_day(eventKinds: _visit), _day(eventKinds: _visit));
      expect(
        _day(eventKinds: _visit).hashCode,
        _day(eventKinds: _visit).hashCode,
      );
    });

    test('every field takes part in equality', () {
      for (final other in [
        _day(date: '2026-11-03'),
        _day(dayNumber: '3'),
        _day(label: 'Other'),
        _day(inMonth: false),
        _day(eventKinds: _visit),
      ]) {
        expect(other, isNot(_day()));
      }
    });

    test('needs a date, a number and a spoken label', () {
      expect(() => _day(date: ''), throwsAssertionError);
      expect(() => _day(dayNumber: ''), throwsAssertionError);
      expect(() => _day(label: ''), throwsAssertionError);
    });
  });

  group('CalendarMonthView', () {
    test('two views with the same data are equal and hash alike', () {
      expect(_view(), _view());
      expect(_view().hashCode, _view().hashCode);
    });

    test('every field takes part in equality', () {
      for (final other in [
        _view(weekdays: const ['L', 'M', 'X', 'J', 'V', 'S', 'D']),
        _view(days: [_day(date: '2026-11-09')]),
        _view(days: [_day()]),
        _view(today: null),
        _view(selected: '2026-11-02'),
        _view(title: _title()),
      ]) {
        expect(other, isNot(_view()));
      }
    });

    test('today and the selected day are a date or null, never empty', () {
      expect(() => _view(today: ''), throwsAssertionError);
      expect(() => _view(selected: ''), throwsAssertionError);
    });
  });

  group('CalendarMonthTitle', () {
    test('two titles with the same data are equal and hash alike', () {
      expect(_title(), _title());
      expect(_title().hashCode, _title().hashCode);
    });

    test('every field takes part in equality', () {
      for (final other in [
        _title(title: 'January'),
        _title(subtitle: null),
        _title(previousLabel: 'Back'),
        _title(nextLabel: 'On'),
      ]) {
        expect(other, isNot(_title()));
      }
    });

    test('needs a title and the names of its buttons, and a subtitle that is '
        'a text or null', () {
      expect(() => _title(title: ''), throwsAssertionError);
      expect(() => _title(subtitle: ''), throwsAssertionError);
      expect(() => _title(previousLabel: ''), throwsAssertionError);
      expect(() => _title(nextLabel: ''), throwsAssertionError);
    });
  });
}
