import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_pixels.dart';

/// Two weeks, Monday 26 October to Sunday 8 November 2026.
const _dates = [
  '2026-10-26',
  '2026-10-27',
  '2026-10-28',
  '2026-10-29',
  '2026-10-30',
  '2026-10-31',
  '2026-11-01',
  '2026-11-02',
  '2026-11-03',
  '2026-11-04',
  '2026-11-05',
  '2026-11-06',
  '2026-11-07',
  '2026-11-08',
];

const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const _today = '2026-11-03';

String _number(String date) => '${int.parse(date.substring(8))}';

String _label(String date) => 'Day ${_number(date)}';

/// Every kind on the 4th (the absence twice), one visit on the 6th.
const Map<String, List<CalendarEventKind>> _events = {
  '2026-11-04': [
    CalendarEventKind.absence,
    CalendarEventKind.visit,
    CalendarEventKind.absence,
    CalendarEventKind.overnight,
    CalendarEventKind.other,
  ],
  '2026-11-06': [CalendarEventKind.visit],
};

List<CalendarMonthDay> _days({
  Map<String, List<CalendarEventKind>> events = const {},
}) => [
  for (final date in _dates)
    CalendarMonthDay(
      date: date,
      dayNumber: _number(date),
      semanticLabel: _label(date),
      inMonth: date.startsWith('2026-11'),
      eventKinds: events[date] ?? const [],
    ),
];

const _title = CalendarMonthTitle(
  title: 'November',
  subtitle: '2026',
  previousLabel: 'Previous month',
  nextLabel: 'Next month',
);

CalendarMonthView _view({
  Map<String, List<CalendarEventKind>> events = const {},
  String? today = _today,
  String? selected,
  List<String> weekdays = _weekdays,
  List<CalendarMonthDay>? days,
  CalendarMonthTitle? title,
}) => CalendarMonthView(
  weekdays: weekdays,
  days: days ?? _days(events: events),
  today: today,
  selected: selected,
  title: title,
);

CalendarMonth _month({
  CalendarMonthView? view,
  ValueChanged<String>? onDayTap,
  VoidCallback? onPrevious,
  VoidCallback? onNext,
  bool disabled = false,
}) => CalendarMonth(
  view: view ?? _view(),
  onDayTap: disabled ? null : (onDayTap ?? (_) {}),
  onPrevious: onPrevious,
  onNext: onNext,
);

/// The merged label of the title: the month and its subtitle, one per line.
const _heading = 'November\n2026';

const _previous = Key('calendar.previous');
const _next = Key('calendar.next');

Finder _day(String date) => find.byKey(Key('calendar.day.$date'));
Finder _disc(String date) => find.byKey(Key('calendar.disc.$date'));
Finder _markers(String date) => find.byKey(Key('calendar.markers.$date'));

BoxDecoration? _decoration(WidgetTester tester, String date) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: _disc(date),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration?;

Text _numberText(WidgetTester tester, String date) => tester.widget<Text>(
  find.descendant(of: _day(date), matching: find.text(_number(date))),
);

ButtonStyle _style(WidgetTester tester, String date) =>
    tester.widget<TextButton>(_day(date)).style!;

List<Color> _markerColors(WidgetTester tester, String date) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _markers(date), matching: find.byType(DecoratedBox)),
  ))
    (box.decoration as ShapeDecoration).color!,
];

/// A widget test on a surface tall enough for the whole grid.
void _widgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    tester.view
      ..physicalSize = const Size(800, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

void main() {
  final themes = [('light', CompappTheme.light), ('dark', CompappTheme.dark)];

  group('content', () {
    _widgets('draws the weekdays and every day in order, a row per week', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month()));

      expect(find.text('M'), findsOneWidget);
      expect(find.text('T'), findsNWidgets(2));
      for (final week in [_dates.sublist(0, 7), _dates.sublist(7)]) {
        final lefts = [for (final d in week) tester.getTopLeft(_day(d)).dx];
        expect(lefts, [...lefts]..sort());
        final tops = {for (final d in week) tester.getTopLeft(_day(d)).dy};
        expect(tops, hasLength(1));
      }
      expect(
        tester.getTopLeft(_day(_dates[7])).dy,
        greaterThan(tester.getTopLeft(_day(_dates[0])).dy),
      );
      for (final date in _dates) {
        expect(
          find.descendant(of: _day(date), matching: find.text(_number(date))),
          findsOneWidget,
        );
      }
    });

    _widgets('has its keys', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(events: _events))));

      for (final key in [
        'calendar.month',
        'calendar.week.2026-10-26',
        'calendar.week.2026-11-02',
        'calendar.day.2026-11-04',
        'calendar.disc.2026-11-04',
        'calendar.markers.2026-11-04',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
    });

    _widgets('sits on a Clay card with the radius of a tile', (tester) async {
      await tester.pumpWidget(host(_month()));

      final card = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byKey(const Key('calendar.month')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = card.decoration as BoxDecoration;
      expect(
        decoration.color,
        CompappTheme.light.colorScheme.surfaceContainerLowest,
      );
      expect(decoration.boxShadow, AppShadows.clay);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.tile));
    });
  });

  group('title', () {
    _widgets('without a title there is no heading and no buttons', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month()));

      expect(find.byKey(const Key('calendar.title')), findsNothing);
      expect(find.byType(AppButton), findsNothing);
    });

    _widgets('shows the month and its subtitle over the card, then the two '
        'Glass buttons with their arrows', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(title: _title))));

      final month = tester.widget<Text>(find.text('November'));
      expect(month.style!.fontFamily, AppTypography.display.fontFamily);
      expect(month.style!.fontSize, AppTypography.display.fontSize);
      expect(find.text('2026'), findsOneWidget);
      final card = tester.getRect(
        find.byKey(const Key('calendar.week.2026-10-26')),
      );
      expect(tester.getRect(find.text('2026')).bottom, lessThan(card.top));
      final previous = tester.widget<AppButton>(find.byKey(_previous));
      final next = tester.widget<AppButton>(find.byKey(_next));
      expect(previous.icon, AppIcons.back);
      expect(next.icon, AppIcons.forward);
      expect(previous.variant, AppButtonVariant.glass);
      expect(next.variant, AppButtonVariant.glass);
      expect(
        tester.getCenter(find.byKey(_previous)).dx,
        lessThan(tester.getCenter(find.byKey(_next)).dx),
      );
      expect(
        tester.getCenter(find.text('November')).dx,
        lessThan(tester.getCenter(find.byKey(_previous)).dx),
      );
    });

    _widgets('the buttons report previous and next; null disables them', (
      tester,
    ) async {
      final taps = <String>[];
      await tester.pumpWidget(
        host(
          _month(
            view: _view(title: _title),
            onPrevious: () => taps.add('previous'),
            onNext: () => taps.add('next'),
          ),
        ),
      );
      await tester.tap(find.byKey(_previous));
      await tester.tap(find.byKey(_next));
      expect(taps, ['previous', 'next']);

      await tester.pumpWidget(host(_month(view: _view(title: _title))));
      expect(tester.widget<AppButton>(find.byKey(_previous)).onPressed, isNull);
      expect(tester.widget<AppButton>(find.byKey(_next)).onPressed, isNull);
    });

    _widgets('the title is one heading, then each button by its label, '
        'then the days', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _month(
            view: _view(title: _title),
            onPrevious: () {},
            onNext: () {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byKey(const Key('calendar.title'))),
        isSemantics(label: _heading, isHeader: true),
      );
      expect(semanticsLabels(tester), [
        _heading,
        'Previous month',
        'Next month',
        for (final d in _dates) _label(d),
      ]);
      handle.dispose();
    });

    _widgets('mirrors in right to left: the title at the right, the arrows '
        'pointing the other way', (tester) async {
      await tester.pumpWidget(
        host(
          _month(view: _view(title: _title)),
          direction: TextDirection.rtl,
        ),
      );

      expect(
        tester.getCenter(find.text('November')).dx,
        greaterThan(tester.getCenter(find.byKey(_previous)).dx),
      );
      expect(
        tester.getCenter(find.byKey(_previous)).dx,
        greaterThan(tester.getCenter(find.byKey(_next)).dx),
      );
      expect(AppIcons.back.matchTextDirection, isTrue);
    });
  });

  group('markers', () {
    for (final (name, theme) in themes) {
      _widgets('a day shows one dot per kind of its events, in the order '
          'they first appear, in the colour of the kind ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            _month(view: _view(events: _events)),
            theme: theme,
          ),
        );
        final scheme = theme.colorScheme;
        final colors = theme.extension<AppColors>()!;

        expect(_markerColors(tester, '2026-11-04'), [
          scheme.onSurfaceVariant,
          colors.lightAzure,
          colors.lightAmber,
          colors.lightTeal,
        ]);
        expect(_markerColors(tester, '2026-11-06'), [colors.lightAzure]);
      });
    }

    _widgets('a day without events has no markers', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(events: _events))));

      expect(_markers('2026-11-05'), findsNothing);
      expect(find.byKey(const Key('calendar.marker.visit')), findsNWidgets(2));
    });

    _widgets('the markers sit in the band under the disc, inside the column '
        'of their day', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(events: _events))));

      final disc = tester.getRect(_disc('2026-11-04'));
      final markers = tester.getRect(_markers('2026-11-04'));
      final cell = tester.getRect(_day('2026-11-04'));
      expect(markers.top, greaterThanOrEqualTo(disc.bottom));
      expect(markers.bottom, lessThanOrEqualTo(cell.bottom + 0.01));
      expect(markers.center.dx, moreOrLessEquals(disc.center.dx));
      expect(
        tester.getSize(find.byKey(const Key('calendar.marker.visit')).first),
        const Size.square(AppSizes.calendarMarker),
      );
    });
  });

  group('callbacks', () {
    _widgets('a tap on the number or on the markers reports the date of the '
        'day', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(
        host(
          _month(
            view: _view(events: _events),
            onDayTap: taps.add,
          ),
        ),
      );

      await tester.tap(_disc('2026-11-04'));
      await tester.tap(_markers('2026-11-06'));
      expect(taps, ['2026-11-04', '2026-11-06']);
    });

    _widgets('a day outside the month still takes taps', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(host(_month(onDayTap: taps.add)));

      await tester.tap(_day('2026-10-27'));
      expect(taps, ['2026-10-27']);
    });

    _widgets('a null onDayTap disables the days', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_month(disabled: true)));

      expect(tester.widget<TextButton>(_day('2026-11-04')).onPressed, isNull);
      expect(
        tester.getSemantics(_day('2026-11-04')),
        isSemantics(
          label: _label('2026-11-04'),
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasSelectedState: true,
          isSelected: false,
        ),
      );
      handle.dispose();
    });
  });

  group('semantics', () {
    _widgets('each day is one button named by its label, with a selected '
        'state; nothing else says anything', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          _month(
            view: _view(events: _events, selected: '2026-11-05'),
          ),
        ),
      );

      expect(semanticsLabels(tester), [for (final d in _dates) _label(d)]);
      for (final date in _dates) {
        expect(
          tester.getSemantics(_day(date)),
          isSemantics(
            label: _label(date),
            isButton: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasSelectedState: true,
            isSelected: date == '2026-11-05',
            hasTapAction: true,
            hasFocusAction: true,
          ),
          reason: date,
        );
      }
      handle.dispose();
    });

    _widgets('the button of a day is at least the least target', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month()));

      for (final date in _dates) {
        final size = tester.getSize(_day(date));
        expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
        expect(size.height, greaterThanOrEqualTo(AppSizes.minTarget));
      }
    });
  });

  group('look', () {
    for (final (name, theme) in themes) {
      _widgets('today is an iris disc, the selected day the lens, a day '
          'outside the month muted ($name)', (tester) async {
        await tester.pumpWidget(
          host(
            _month(view: _view(selected: '2026-11-05')),
            theme: theme,
          ),
        );
        final scheme = theme.colorScheme;
        final colors = theme.extension<AppColors>()!;

        final today = _decoration(tester, _today)!;
        expect(today.color, scheme.primary);
        expect(today.border, isNull);
        expect(today.boxShadow, AppShadows.navActive);
        expect(_numberText(tester, _today).style!.color, scheme.onPrimary);

        final lens = _decoration(tester, '2026-11-05')!;
        expect(lens.color, scheme.surfaceContainerLowest);
        expect(
          lens.border,
          Border.all(
            color: scheme.primary,
            width: AppSizes.borderEmphasis,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        );
        expect(lens.boxShadow, AppShadows.navActive);
        final lensText = _numberText(tester, '2026-11-05').style!;
        expect(lensText.color, colors.irisDeep);
        expect(lensText.fontWeight, FontWeight.w800);

        expect(_decoration(tester, '2026-11-06'), const BoxDecoration());
        expect(
          _numberText(tester, '2026-11-06').style!.color,
          scheme.onSurface,
        );
        final outside = _numberText(tester, '2026-10-27').style!;
        expect(outside.color, scheme.onSurfaceVariant);
        expect(outside.fontWeight, FontWeight.w500);

        expectContrast(
          {
            'today': (scheme.onPrimary, scheme.primary),
            'lens': (colors.irisDeep, scheme.surfaceContainerLowest),
            'day': (scheme.onSurface, scheme.surfaceContainerLowest),
            'outside': (scheme.onSurfaceVariant, scheme.surfaceContainerLowest),
          },
          minimum: 4.5,
          reason: name,
        );
      });
    }

    _widgets('today that is selected stays iris, ringed in ink', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month(view: _view(selected: _today))));
      final scheme = CompappTheme.light.colorScheme;

      final decoration = _decoration(tester, _today)!;
      expect(decoration.color, scheme.primary);
      expect(
        decoration.border,
        Border.all(
          color: scheme.onSurface,
          width: AppSizes.borderEmphasis,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      );
      expect(_numberText(tester, _today).style!.color, scheme.onPrimary);
    });

    _widgets('the disc of a day is round, at least its token wide', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(_month(view: _view(selected: '2026-11-05'))),
      );

      for (final date in [_today, '2026-11-05']) {
        final size = tester.getSize(_disc(date));
        expect(size, const Size.square(AppSizes.calendarDay), reason: date);
      }
    });

    _widgets('a focused day draws the ink ring outside its cell', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(_month(view: _view(selected: '2026-11-05'))),
      );
      final scheme = CompappTheme.light.colorScheme;

      for (final date in ['2026-11-05', '2026-11-06']) {
        final style = _style(tester, date);
        final side = style.side!.resolve({WidgetState.focused})!;
        expect(side.color, scheme.onSurface, reason: date);
        expect(side.width, AppSizes.borderEmphasis, reason: date);
        expect(side.strokeAlign, BorderSide.strokeAlignOutside, reason: date);
        expect(style.side!.resolve({}), BorderSide.none, reason: date);
      }
    });
  });

  group('large text and narrow columns', () {
    for (final scale in [1.0, 2.0]) {
      _widgets('fits 320 wide at text scale $scale with every marker, '
          'without overflow', (tester) async {
        await loadBundledFonts();
        await tester.pumpWidget(
          host(
            _month(
              view: _view(events: _events, selected: '2026-11-28'),
            ),
            textScale: scale,
          ),
        );

        expect(tester.takeException(), isNull);
        final grid = tester.getRect(find.byType(CalendarMonth));
        expect(grid.width, hostWidth);
        // The markers stay inside the column of their day.
        final column = (grid.width - 2 * (AppSpacing.sm + AppSpacing.xs)) / 7;
        expect(
          tester.getSize(_markers('2026-11-04')).width,
          lessThanOrEqualTo(column + 0.01),
        );
        // The disc grows with its number and stays above the band.
        final disc = tester.getRect(_disc(_today));
        expect(
          disc.height,
          greaterThanOrEqualTo(
            tester.getSize(find.text(_number(_today))).height,
          ),
        );
        expect(
          tester.getRect(_markers('2026-11-04')).top,
          greaterThanOrEqualTo(tester.getRect(_disc('2026-11-04')).bottom),
        );
      });
    }

    _widgets('can be measured by intrinsic sizing, as the goldens do', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month(view: _view(events: _events))));
      final box = tester.renderObject<RenderBox>(find.byType(CalendarMonth));

      expect(box.getMinIntrinsicHeight(hostWidth), box.size.height);
      expect(
        box.getDryLayout(const BoxConstraints.tightFor(width: hostWidth)),
        box.size,
      );
    });
  });

  group('right to left', () {
    _widgets('mirrors the columns: the first weekday at the right', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _month(view: _view(events: _events)),
          direction: TextDirection.rtl,
        ),
      );

      expect(
        tester.getCenter(_day(_dates[7])).dx,
        greaterThan(tester.getCenter(_day(_dates[8])).dx),
      );
      expect(
        tester.getCenter(_markers('2026-11-04')).dx,
        moreOrLessEquals(tester.getCenter(_disc('2026-11-04')).dx),
      );
    });
  });

  group('asserts', () {
    final cases = <String, CalendarMonthView>{
      'seven weekdays': _view(weekdays: _weekdays.sublist(1)),
      'whole weeks': _view(days: _days().sublist(1)),
      'some days': _view(days: const []),
      'dates in order': _view(days: _days().reversed.toList()),
      'a label that says the number': _view(
        days: [
          for (final day in _days())
            CalendarMonthDay(
              date: day.date,
              dayNumber: day.dayNumber,
              semanticLabel: 'A day',
            ),
        ],
      ),
    };
    for (final MapEntry(key: name, value: view) in cases.entries) {
      _widgets('asserts $name', (tester) async {
        await tester.pumpWidget(host(_month(view: view)));
        expect(tester.takeException(), isAssertionError);
      });
    }
  });

  group('the focus ring beside a filled day', () {
    Future<void> focusDay(WidgetTester tester, String date) async {
      for (var i = 0; i < 40; i++) {
        final context = FocusManager.instance.primaryFocus?.context;
        if (context?.findAncestorWidgetOfExactType<TextButton>()?.key ==
            Key('calendar.day.$date')) {
          await tester.pumpAndSettle();
          return;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      fail('focus never reached $date');
    }

    for (final direction in TextDirection.values) {
      for (final focused in ['2026-11-02', '2026-11-04']) {
        _widgets('draws its ring on all four sides next to today, '
            '$focused, ${direction.name}', (tester) async {
          final ink = CompappTheme.light.colorScheme.onSurface;
          await tester.pumpWidget(host(_month(), direction: direction));
          await focusDay(tester, focused);

          final boundary = tester.getTopLeft(find.byKey(hostBoundaryKey));
          final r = tester.getRect(_day(focused)).shift(-boundary);
          const w = AppSizes.borderEmphasis;
          final sides = {
            'top': Rect.fromCenter(
              center: Offset(r.center.dx, r.top - w / 2),
              width: w * 2,
              height: w,
            ),
            'bottom': Rect.fromCenter(
              center: Offset(r.center.dx, r.bottom + w / 2),
              width: w * 2,
              height: w,
            ),
            'left': Rect.fromLTWH(r.left - w, r.center.dy - w, w, w * 2),
            'right': Rect.fromLTWH(r.right, r.center.dy - w, w, w * 2),
          };
          for (final MapEntry(key: side, value: region) in sides.entries) {
            final pixels = await paintedPixels(
              tester,
              hostBoundaryKey,
              region: region,
            );
            expect(
              countPixels(pixels, ink),
              greaterThan(0),
              reason: 'the $side of the ring of $focused',
            );
          }
        });
      }
    }
  });
}
