import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarMonthDay _day({
  String date = '2026-11-02',
  String dayNumber = '2',
  String label = 'Monday 2 November',
  bool inMonth = true,
  bool hasTurn = false,
}) => CalendarMonthDay(
  date: date,
  dayNumber: dayNumber,
  semanticLabel: label,
  inMonth: inMonth,
  hasTurn: hasTurn,
);

CalendarMonthRibbon _ribbon({
  int week = 0,
  int start = 1,
  int end = 3,
  int lane = 0,
  CalendarEventKind kind = CalendarEventKind.absence,
  int? joinOrder = 2,
  bool continuesBefore = false,
  bool continuesAfter = false,
}) => CalendarMonthRibbon(
  week: week,
  start: start,
  end: end,
  lane: lane,
  kind: kind,
  joinOrder: joinOrder,
  continuesBefore: continuesBefore,
  continuesAfter: continuesAfter,
);

CalendarMonthView _view({
  List<String> weekdays = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
  List<CalendarMonthDay>? days,
  List<CalendarMonthRibbon>? ribbons,
  String? today = '2026-11-02',
  String? selected,
  CalendarMonthTitle? title,
}) => CalendarMonthView(
  weekdays: weekdays,
  days: days ?? [_day()],
  ribbons: ribbons ?? [_ribbon()],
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
    test('is in the month by default', () {
      expect(_day().inMonth, isTrue);
    });

    test('has no turn by default', () {
      expect(
        const CalendarMonthDay(
          date: 'd',
          dayNumber: '1',
          semanticLabel: '1',
        ).hasTurn,
        isFalse,
      );
    });

    test('two days with the same data are equal and hash alike', () {
      expect(_day(), _day());
      expect(_day().hashCode, _day().hashCode);
    });

    test('every field takes part in equality', () {
      for (final other in [
        _day(date: '2026-11-03'),
        _day(dayNumber: '3'),
        _day(label: 'Other'),
        _day(inMonth: false),
        _day(hasTurn: true),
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

  group('CalendarMonthRibbon', () {
    test('goes on neither side by default', () {
      final ribbon = _ribbon();
      expect(ribbon.continuesBefore, isFalse);
      expect(ribbon.continuesAfter, isFalse);
    });

    test('two ribbons with the same data are equal and hash alike', () {
      expect(_ribbon(), _ribbon());
      expect(_ribbon().hashCode, _ribbon().hashCode);
    });

    test('every field takes part in equality', () {
      for (final other in [
        _ribbon(week: 1),
        _ribbon(start: 0),
        _ribbon(end: 4),
        _ribbon(lane: 1),
        _ribbon(kind: CalendarEventKind.visit, joinOrder: null),
        _ribbon(joinOrder: 3),
        _ribbon(continuesBefore: true),
        _ribbon(continuesAfter: true),
      ]) {
        expect(other, isNot(_ribbon()));
      }
    });

    test('covers columns 0 to 6, start first, in a week and a lane', () {
      expect(() => _ribbon(week: -1), throwsAssertionError);
      expect(() => _ribbon(start: -1), throwsAssertionError);
      expect(() => _ribbon(end: 7), throwsAssertionError);
      expect(() => _ribbon(start: 5, end: 4), throwsAssertionError);
      expect(() => _ribbon(lane: -1), throwsAssertionError);
      expect(_ribbon(start: 0, end: 6).start, 0);
    });

    test('an absence has the join order of the member away, and only it', () {
      expect(() => _ribbon(joinOrder: null), throwsAssertionError);
      expect(
        () => _ribbon(kind: CalendarEventKind.overnight),
        throwsAssertionError,
      );
      expect(
        _ribbon(kind: CalendarEventKind.other, joinOrder: null).joinOrder,
        isNull,
      );
    });
  });

  group('CalendarMonthView', () {
    test('has no ribbons by default', () {
      expect(
        CalendarMonthView(weekdays: const [], days: [_day()]).ribbons,
        isEmpty,
      );
    });

    test('two views with the same data are equal and hash alike', () {
      expect(_view(), _view());
      expect(_view().hashCode, _view().hashCode);
    });

    test('every field takes part in equality', () {
      for (final other in [
        _view(weekdays: const ['L', 'M', 'X', 'J', 'V', 'S', 'D']),
        _view(days: [_day(date: '2026-11-09')]),
        _view(ribbons: const []),
        _view(ribbons: [_ribbon(lane: 1)]),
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
