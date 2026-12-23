import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/calendar_band_painter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/contrast.dart';
import '../helpers/host.dart';
import '../helpers/painted_pixels.dart';
import '../helpers/word_breaks.dart';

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

/// Luis (teal) away from Thursday 29 October to Wednesday 4 November, across
/// the week break; Ana (rose) away on the 4th; Carlos (azure) away on the 4th
/// too, in a third lane that is not drawn; an overnight stay on the 6th and
/// 7th; the boiler check (other) on the 5th and a visit on the 8th.
const _luisBefore = CalendarMonthRibbon(
  week: 0,
  start: 3,
  end: 6,
  lane: 0,
  kind: CalendarEventKind.absence,
  joinOrder: 3,
  continuesAfter: true,
);
const _luisAfter = CalendarMonthRibbon(
  week: 1,
  start: 0,
  end: 2,
  lane: 0,
  kind: CalendarEventKind.absence,
  joinOrder: 3,
  continuesBefore: true,
);
const _ana = CalendarMonthRibbon(
  week: 1,
  start: 2,
  end: 2,
  lane: 1,
  kind: CalendarEventKind.absence,
  joinOrder: 0,
);
const _carlos = CalendarMonthRibbon(
  week: 1,
  start: 2,
  end: 2,
  lane: 2,
  kind: CalendarEventKind.absence,
  joinOrder: 1,
);
const _overnight = CalendarMonthRibbon(
  week: 1,
  start: 4,
  end: 5,
  lane: 0,
  kind: CalendarEventKind.overnight,
);
const _other = CalendarMonthRibbon(
  week: 1,
  start: 3,
  end: 3,
  lane: 0,
  kind: CalendarEventKind.other,
);
const _visit = CalendarMonthRibbon(
  week: 1,
  start: 6,
  end: 6,
  lane: 0,
  kind: CalendarEventKind.visit,
);
const List<CalendarMonthRibbon> _ribbons = [
  _luisBefore,
  _luisAfter,
  _ana,
  _carlos,
  _overnight,
  _other,
  _visit,
];

List<CalendarMonthDay> _days({Set<String> turns = const {}}) => [
  for (final date in _dates)
    CalendarMonthDay(
      date: date,
      dayNumber: _number(date),
      semanticLabel: _label(date),
      inMonth: date.startsWith('2026-11'),
      hasTurn: turns.contains(date),
    ),
];

const _title = CalendarMonthTitle(
  title: 'November',
  subtitle: '2026',
  previousLabel: 'Previous month',
  nextLabel: 'Next month',
);

CalendarMonthView _view({
  List<CalendarMonthRibbon> ribbons = const [],
  String? today = _today,
  String? selected,
  List<String> weekdays = _weekdays,
  List<CalendarMonthDay>? days,
  CalendarMonthTitle? title,
}) => CalendarMonthView(
  weekdays: weekdays,
  days: days ?? _days(),
  ribbons: ribbons,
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
Finder _numberOf(String date) =>
    find.descendant(of: _disc(date), matching: find.byType(Text));
Finder _band(String firstDate) =>
    find.byKey(Key('calendar.ribbons.$firstDate'));

CalendarBandPainter _painter(WidgetTester tester, String firstDate) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: _band(firstDate),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as CalendarBandPainter;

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

Text _numberText(WidgetTester tester, String date) =>
    tester.widget<Text>(_numberOf(date));

/// The width a number is painted at over the width it is laid out at: 1 for
/// one that is not shrunk.
double _shrink(WidgetTester tester, String date) =>
    tester.getRect(_numberOf(date)).width /
    tester.getSize(_numberOf(date)).width;

/// The dates of [_days] with other numbers, so two-digit ones stand side by
/// side, among them today and the day after it.
const _numbers = [
  ['1', '8', '10', '20', '28', '30', '31'],
  ['9', '11', '12', '23', '24', '25', '26'],
];

List<CalendarMonthDay> _numberedDays({Set<String> turns = const {}}) {
  final numbers = [for (final week in _numbers) ...week];
  return [
    for (final (i, date) in _dates.indexed)
      CalendarMonthDay(
        date: date,
        dayNumber: numbers[i],
        semanticLabel: 'Day ${numbers[i]}',
        hasTurn: turns.contains(date),
      ),
  ];
}

ButtonStyle _style(WidgetTester tester, String date) =>
    tester.widget<TextButton>(_day(date)).style!;

/// A widget test on a surface tall enough for the whole grid.
void _widgets(
  String description,
  Future<void> Function(WidgetTester tester) body, {
  TestVariant<Object?> variant = const DefaultTestVariant(),
}) {
  testWidgets(description, variant: variant, (tester) async {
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
          find.descendant(of: _disc(date), matching: find.text(_number(date))),
          findsOneWidget,
        );
      }
    });

    _widgets('has its keys', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(ribbons: _ribbons))));

      for (final key in [
        'calendar.month',
        'calendar.week.2026-10-26',
        'calendar.week.2026-11-02',
        'calendar.day.2026-11-04',
        'calendar.disc.2026-11-04',
        'calendar.ribbons.2026-10-26',
        'calendar.ribbons.2026-11-02',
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

  group('ribbons', () {
    for (final (name, theme) in themes) {
      _widgets('an absence is a ribbon in the light of the member away, any '
          'other kind a ribbon or a one-day dot in the colour of its kind, '
          'each with an edge of on-light over its colour ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            _month(view: _view(ribbons: _ribbons)),
            theme: theme,
          ),
        );
        final colors = theme.extension<AppColors>()!;
        CalendarBandMark mark(
          CalendarMonthRibbon ribbon,
          Color fill, {
          bool dot = false,
        }) => CalendarBandMark(
          start: ribbon.start,
          end: ribbon.end,
          lane: ribbon.lane,
          fill: fill,
          edge: Color.lerp(fill, colors.onLight, AppDecor.ribbonEdge)!,
          dot: dot,
          continuesBefore: ribbon.continuesBefore,
          continuesAfter: ribbon.continuesAfter,
        );

        expect(_painter(tester, '2026-10-26').marks, [
          mark(_luisBefore, colors.lightTeal),
        ]);
        expect(_painter(tester, '2026-11-02').marks, [
          mark(_luisAfter, colors.lightTeal),
          mark(_ana, colors.lightAt(0)),
          mark(_carlos, colors.lightAt(1)),
          mark(_overnight, colors.lightAmber),
          mark(_other, colors.lightTeal, dot: true),
          mark(_visit, colors.lightAzure, dot: true),
        ]);
      });
    }

    test('the edge keeps 3:1 against day clay for every light (the lights '
        'themselves keep it against night clay)', () {
      final clay = CompappTheme.light.colorScheme.surface;
      for (final light in AppColors.light.lights) {
        final edge = Color.lerp(
          light,
          AppColors.light.onLight,
          AppDecor.ribbonEdge,
        )!;
        expect(
          contrastRatio(edge, clay),
          greaterThanOrEqualTo(3),
          reason: '$light',
        );
      }
    });

    _widgets('a week without ribbons paints nothing', (tester) async {
      await tester.pumpWidget(host(_month()));

      expect(_painter(tester, '2026-10-26').marks, isEmpty);
      expect(_painter(tester, '2026-11-02').marks, isEmpty);
    });

    _widgets('the band lies under the discs, over the bottom of the cells', (
      tester,
    ) async {
      await tester.pumpWidget(host(_month(view: _view(ribbons: _ribbons))));

      final band = tester.getRect(_band('2026-11-02'));
      final cell = tester.getRect(_day('2026-11-04'));
      expect(band.height, AppSizes.calendarBand);
      expect(
        band.top,
        greaterThanOrEqualTo(tester.getRect(_disc('2026-11-04')).bottom),
      );
      expect(band.bottom, moreOrLessEquals(cell.bottom));
    });

    _widgets('paints a ribbon in its light where its columns are, and a '
        'ribbon past the lanes nowhere', (tester) async {
      await tester.pumpWidget(host(_month(view: _view(ribbons: _ribbons))));
      const colors = AppColors.light;
      final boundary = tester.getTopLeft(find.byKey(hostBoundaryKey));
      final band = tester.getRect(_band('2026-11-02')).shift(-boundary);
      final column = band.width / 7;
      Rect lane(int lane, int col) => Rect.fromLTWH(
        band.left + col * column + column / 2 - 1,
        band.top + CalendarBandPainter.laneTop(lane) + 2,
        2,
        AppSizes.calendarRibbon - 4,
      );

      final luis = await paintedPixels(
        tester,
        hostBoundaryKey,
        region: lane(0, 1),
      );
      expect(countPixels(luis, colors.lightTeal), luis.length);
      final ana = await paintedPixels(
        tester,
        hostBoundaryKey,
        region: lane(1, 2),
      );
      expect(countPixels(ana, colors.lightAt(0)), ana.length);
      // Carlos is in the third lane, which would fall under the band.
      final third = await paintedPixels(
        tester,
        hostBoundaryKey,
        region: lane(CalendarBandPainter.lanes, 2),
      );
      expect(countPixels(third, colors.lightAt(1)), 0);
    });
  });

  group('callbacks', () {
    _widgets('a tap on the number or on the ribbons reports the date of the '
        'day', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(
        host(
          _month(
            view: _view(ribbons: _ribbons),
            onDayTap: taps.add,
          ),
        ),
      );

      // The disc is drawn over the button and ignores the pointer.
      await tester.tapAt(tester.getCenter(_disc('2026-11-04')));
      final band = tester.getRect(_band('2026-11-02'));
      final cell = tester.getRect(_day('2026-11-06'));
      await tester.tapAt(Offset(cell.center.dx, band.center.dy));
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
            view: _view(ribbons: _ribbons, selected: '2026-11-05'),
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

    _widgets(
      'the selected flag follows the selected day, on the button',
      (tester) async {
        final handle = tester.ensureSemantics();

        for (final selected in ['2026-11-05', '2026-11-06']) {
          await tester.pumpWidget(
            host(_month(view: _view(selected: selected))),
          );

          for (final date in ['2026-11-05', '2026-11-06']) {
            expect(
              tester.getSemantics(_day(date)),
              isSemantics(
                label: _label(date),
                isButton: true,
                hasSelectedState: true,
                isSelected: date == selected,
              ),
              reason: '$date with $selected selected',
            );
          }
        }
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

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

  group('turns', () {
    /// A turn on today (iris disc), on the 5th (the boiler check dot) and on
    /// the 4th (two absence ribbons).
    const turns = {_today, '2026-11-04', '2026-11-05'};

    Finder marker(String date) => find.byKey(Key('calendar.turn.$date'));

    BoxDecoration markerDecoration(WidgetTester tester, String date) =>
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: marker(date),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;

    CalendarMonth withTurns() => _month(
      view: _view(
        ribbons: _ribbons,
        days: _days(turns: turns),
      ),
    );

    void expectCentred(WidgetTester tester, String date) => expect(
      tester.getCenter(marker(date)).dx,
      moreOrLessEquals(tester.getCenter(_disc(date)).dx),
      reason: date,
    );

    _widgets('draws a marker only on a day with a turn', (tester) async {
      await tester.pumpWidget(host(withTurns()));

      for (final date in _dates) {
        expect(
          marker(date),
          turns.contains(date) ? findsOneWidget : findsNothing,
          reason: date,
        );
      }
    });

    for (final (name, theme) in themes) {
      _widgets('the marker is a small ink square edged in clay, centred in '
          'the disc ($name)', (tester) async {
        await tester.pumpWidget(host(withTurns(), theme: theme));
        final scheme = theme.colorScheme;

        for (final date in turns) {
          final decoration = markerDecoration(tester, date);
          expect(decoration.color, scheme.onSurface, reason: date);
          expect(decoration.shape, BoxShape.rectangle, reason: date);
          expect(
            decoration.borderRadius,
            AppRadius.pebble(AppSizes.calendarMarker),
          );
          expect(
            decoration.border,
            Border.all(color: scheme.surfaceContainerLowest),
          );
          expect(
            tester.getSize(marker(date)),
            const Size.square(AppSizes.calendarMarker),
          );
          expectCentred(tester, date);
        }
        expectContrast(
          {
            'on clay': (scheme.onSurface, scheme.surfaceContainerLowest),
            'edge on today': (scheme.surfaceContainerLowest, scheme.primary),
          },
          minimum: 3,
          reason: name,
        );
      });
    }

    _widgets('the marker stays above the band, beside the ribbons of its day', (
      tester,
    ) async {
      await tester.pumpWidget(host(withTurns()));

      for (final date in ['2026-11-04', '2026-11-05']) {
        expect(
          tester.getRect(marker(date)).bottom,
          lessThanOrEqualTo(tester.getRect(_band('2026-11-02')).top),
          reason: date,
        );
      }
      expect(
        _painter(tester, '2026-11-02').marks.where((mark) => mark.start == 2),
        hasLength(2),
        reason: 'the ribbons of the 4th are still drawn',
      );
    });

    _widgets('adds no semantics node and keeps the label of the day', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(withTurns()));

      expect(semanticsLabels(tester), [for (final d in _dates) _label(d)]);
      handle.dispose();
    });

    _widgets('keeps the button of a day at least the least target and the '
        'disc its size', (tester) async {
      await tester.pumpWidget(host(withTurns()));

      for (final date in turns) {
        final size = tester.getSize(_day(date));
        expect(size.width, greaterThanOrEqualTo(AppSizes.minTarget));
        expect(size.height, greaterThanOrEqualTo(AppSizes.minTarget));
        expect(
          tester.getSize(_disc(date)),
          const Size.square(AppSizes.calendarDay),
        );
      }
    });

    _widgets('stays centred under the number in right to left', (tester) async {
      await tester.pumpWidget(host(withTurns(), direction: TextDirection.rtl));

      for (final date in turns) {
        expectCentred(tester, date);
      }
    });

    group('under the painted number', () {
      setUpAll(loadBundledFonts);

      /// A day outside the month, today, a plain day and the day that is
      /// selected unless today is.
      const marked = {'2026-10-28', _today, '2026-11-05', '2026-11-06'};

      /// Whether [point] is inside the stadium of [disc], [inset] off its
      /// edge.
      bool inDisc(Offset point, Rect disc, {double inset = 0}) {
        final radius = disc.shortestSide / 2;
        final nearest = Offset(
          point.dx.clamp(disc.left + radius, disc.right - radius),
          point.dy.clamp(disc.top + radius, disc.bottom - radius),
        );
        return (point - nearest).distance <= radius - inset;
      }

      /// The baseline of the number of [date] as painted, from the metrics of
      /// the font: the same on every platform, unlike the rasterised ink.
      double baseline(WidgetTester tester, String date) {
        final paragraph = tester.renderObject<RenderParagraph>(_numberOf(date));
        final offset = paragraph.getDryBaseline(
          paragraph.constraints,
          TextBaseline.alphabetic,
        )!;
        return paragraph.localToGlobal(Offset(0, offset)).dy;
      }

      /// The bottom of the lowest row where the number of [date] covers at
      /// least half a pixel of its disc.
      Future<double> numberBottom(
        WidgetTester tester,
        String date,
        Color ground,
      ) async {
        final origin = tester.getTopLeft(find.byKey(hostBoundaryKey));
        final disc = tester.getRect(_disc(date)).shift(-origin);
        final ink = _numberText(tester, date).style!.color!;
        final pixels = await paintedPixels(
          tester,
          hostBoundaryKey,
          region: disc,
        );
        final left = disc.left.floor();
        final width = disc.right.ceil() - left;
        var bottom = disc.top;
        for (var i = 0; i < pixels.length; i++) {
          final corner = Offset(
            (left + i % width).toDouble(),
            (disc.top.floor() + i ~/ width).toDouble(),
          );
          if (inDisc(corner + const Offset(0.5, 0.5), disc, inset: 1.5) &&
              closestColorDistance([pixels[i]], ink) <
                  closestColorDistance([pixels[i]], ground)) {
            bottom = math.max(bottom, corner.dy + 1);
          }
        }
        expect(bottom, greaterThan(disc.top), reason: 'no number on $date');
        return bottom + origin.dy;
      }

      for (final (name, theme) in themes) {
        for (final (scale, width) in const [
          (1.0, hostWidth),
          (1.3, hostWidth),
          (1.5, hostWidth),
          (1.9, hostWidth),
          (2.0, hostWidth),
          (2.0, 288.0),
          (3.0, hostWidth),
          (3.1, hostWidth),
          (3.1, 288.0),
        ]) {
          for (final selected in ['2026-11-06', _today]) {
            _widgets('is centred in the disc, clear of the number and the '
                'edge ($name, text scale $scale, width $width, $selected '
                'selected)', (tester) async {
              Widget month(Set<String> turns) => host(
                _month(
                  view: _view(
                    days: _numberedDays(turns: turns),
                    selected: selected,
                  ),
                ),
                theme: theme,
                textScale: scale,
                width: width,
              );
              final scheme = theme.colorScheme;

              await tester.pumpWidget(month(const {}));
              final numbers = <String, (Rect, Rect, double)>{};
              for (final date in marked) {
                numbers[date] = (
                  tester.getRect(_numberOf(date)),
                  tester.getRect(_disc(date)),
                  await numberBottom(
                    tester,
                    date,
                    date == _today
                        ? scheme.primary
                        : scheme.surfaceContainerLowest,
                  ),
                );
              }

              await tester.pumpWidget(month(marked));
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
              for (final date in marked) {
                final (number, disc, inkBottom) = numbers[date]!;
                final rect = tester.getRect(marker(date));
                expect(
                  tester.getRect(_numberOf(date)),
                  number,
                  reason: 'the number of $date moves',
                );
                expect(tester.getRect(_disc(date)), disc, reason: date);
                expectCentred(tester, date);
                expect(
                  rect.top,
                  greaterThanOrEqualTo(inkBottom),
                  reason: 'the marker covers the number of $date',
                );
                expect(
                  rect.top - baseline(tester, date),
                  greaterThanOrEqualTo(AppSpacing.xs / 2),
                  reason: 'no room for the rounding of a glyph on $date',
                );
                expect(rect.bottom, lessThan(disc.bottom), reason: date);
                for (final corner in [rect.bottomLeft, rect.bottomRight]) {
                  expect(inDisc(corner, disc), isTrue, reason: date);
                }
              }
            });
          }
        }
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
    setUpAll(loadBundledFonts);

    for (final scale in [1.0, 2.0]) {
      _widgets('fits 320 wide at text scale $scale with every ribbon, '
          'without overflow', (tester) async {
        await tester.pumpWidget(
          host(
            _month(
              view: _view(ribbons: _ribbons, selected: '2026-11-28'),
            ),
            textScale: scale,
          ),
        );

        expect(tester.takeException(), isNull);
        final grid = tester.getRect(find.byType(CalendarMonth));
        expect(grid.width, hostWidth);
        // The band is as wide as the inside of the card.
        expect(
          tester.getSize(_band('2026-11-02')).width,
          moreOrLessEquals(grid.width - 2 * (AppSpacing.sm + AppSpacing.xs)),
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
          tester.getRect(_band('2026-11-02')).top,
          greaterThanOrEqualTo(tester.getRect(_disc('2026-11-04')).bottom),
        );
      });
    }

    for (final width in [hostWidth, 288.0, 358.0]) {
      final column = (width - 2 * (AppSpacing.sm + AppSpacing.xs)) / 7;

      _widgets('keeps every number whole on one line, all at one size, at '
          'text scale 3.1 and $width wide', (tester) async {
        final today = _dates[9];
        final selected = _dates[10];
        await tester.pumpWidget(
          host(
            _month(
              view: _view(
                days: _numberedDays(),
                today: today,
                selected: selected,
              ),
            ),
            textScale: 3.1,
            width: width,
          ),
        );

        expect(tester.takeException(), isNull);
        final line = tester.getSize(_numberOf(_dates.first)).height;
        final shrink = _shrink(tester, _dates.first);
        expect(shrink, lessThan(1));
        var widest = 0.0;
        for (final date in _dates) {
          final number = tester.getRect(_numberOf(date));
          final disc = tester.getRect(_disc(date));
          widest = math.max(widest, number.width);
          expect(tester.getSize(_numberOf(date)).height, line, reason: date);
          expectNoMidWordBreaks(tester, _numberOf(date), reason: date);
          expect(
            _shrink(tester, date),
            moreOrLessEquals(shrink, epsilon: 0.001),
            reason: date,
          );
          expect(number.left, greaterThanOrEqualTo(disc.left), reason: date);
          expect(number.top, greaterThanOrEqualTo(disc.top), reason: date);
          expect(number.right, lessThanOrEqualTo(disc.right), reason: date);
          expect(number.bottom, lessThanOrEqualTo(disc.bottom), reason: date);
          expect(
            disc.width,
            lessThanOrEqualTo(column + AppSpacing.xs + 0.01),
            reason: date,
          );
          expect(
            tester.getSize(_day(date)).width,
            greaterThanOrEqualTo(AppSizes.minTarget),
            reason: date,
          );
        }
        // The widest number takes its column, xs short, and no more.
        expect(widest, moreOrLessEquals(column - AppSpacing.xs, epsilon: 1));
        for (var i = 1; i < 7; i++) {
          for (final start in [0, 7]) {
            expect(
              tester.getRect(_numberOf(_dates[start + i])).left,
              greaterThan(
                tester.getRect(_numberOf(_dates[start + i - 1])).right,
              ),
              reason: _dates[start + i],
            );
          }
        }
        // Neither filled disc covers a number beside it.
        expect(
          tester.getRect(_disc(today)).left,
          greaterThanOrEqualTo(
            tester.getRect(_numberOf(_dates[8])).right - 0.5,
          ),
        );
        expect(
          tester.getRect(_disc(selected)).right,
          lessThanOrEqualTo(tester.getRect(_numberOf(_dates[11])).left + 0.5),
        );
      });
    }

    for (final (scale, width) in const [
      (1.0, 288.0),
      (1.5, 288.0),
      (2.0, hostWidth),
    ]) {
      _widgets('leaves numbers that fit their columns at their size, at text '
          'scale $scale and $width wide', (tester) async {
        await tester.pumpWidget(
          host(
            _month(view: _view(days: _numberedDays())),
            textScale: scale,
            width: width,
          ),
        );

        for (final date in _dates) {
          expect(_shrink(tester, date), moreOrLessEquals(1), reason: date);
        }
      });
    }

    _widgets('draws the selected number on the line of the others', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _month(
            view: _view(days: _numberedDays(), selected: _dates[11]),
          ),
        ),
      );

      // Where the glyphs sit in their line, which the leading decides.
      double glyphTop(String date) => tester
          .renderObject<RenderParagraph>(_numberOf(date))
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 2),
          )
          .first
          .top;

      expect(glyphTop(_dates[11]), glyphTop(_dates[10]));
    });

    _widgets('fits the numbers again when the text scale changes', (
      tester,
    ) async {
      final month = _month(view: _view(days: _numberedDays()));
      await tester.pumpWidget(host(month, textScale: 2.5));
      final before = _shrink(tester, _dates.first);

      await tester.pumpWidget(host(month, textScale: 3.1));
      await tester.pumpAndSettle();

      expect(_shrink(tester, _dates.first), lessThan(before));
    });

    for (final scale in [1.0, 3.1]) {
      _widgets('can be measured by intrinsic sizing, as the goldens do, at '
          'text scale $scale', (tester) async {
        await tester.pumpWidget(
          host(
            _month(view: _view(ribbons: _ribbons)),
            textScale: scale,
          ),
        );
        final box = tester.renderObject<RenderBox>(find.byType(CalendarMonth));

        expect(box.getMinIntrinsicHeight(hostWidth), box.size.height);
        expect(
          box.getDryLayout(const BoxConstraints.tightFor(width: hostWidth)),
          box.size,
        );
        // Unbounded, every column asks for a tap target.
        expect(
          box.getMaxIntrinsicWidth(double.infinity),
          greaterThanOrEqualTo(
            7 * AppSizes.minTarget + 2 * (AppSpacing.sm + AppSpacing.xs),
          ),
        );
      });
    }
  });

  group('month name', () {
    setUpAll(loadBundledFonts);

    // A 390 wide phone less its two screen margins.
    const width = 390 - 2 * AppSpacing.md;
    const inner = width - AppSpacing.xs;
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];

    Future<void> pump(
      WidgetTester tester,
      String name, {
      double textScale = 2,
      TextDirection direction = TextDirection.ltr,
    }) => tester.pumpWidget(
      host(
        _month(
          view: _view(
            title: CalendarMonthTitle(
              title: name,
              subtitle: '2026',
              previousLabel: 'Previous month',
              nextLabel: 'Next month',
            ),
          ),
          onPrevious: () {},
          onNext: () {},
        ),
        textScale: textScale,
        direction: direction,
        width: width,
      ),
    );

    Rect heading(WidgetTester tester) =>
        tester.getRect(find.byKey(const Key('calendar.title')));
    Rect month(WidgetTester tester) =>
        tester.getRect(find.byType(CalendarMonth));

    /// How much the name is drawn smaller than it is laid out.
    double shrink(WidgetTester tester, String name) =>
        tester.getRect(find.text(name)).width /
        tester.getSize(find.text(name)).width;

    int lines(WidgetTester tester, String name) => tester
        .renderObject<RenderParagraph>(find.text(name))
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: name.length),
        )
        .map((box) => box.top)
        .toSet()
        .length;

    void expectBesideTheName(WidgetTester tester) {
      final previous = tester.getRect(find.byKey(_previous));
      final next = tester.getRect(find.byKey(_next));
      expect(next.right, month(tester).right);
      expect(previous.right, next.left - AppSpacing.sm);
      expect(heading(tester).left, month(tester).left + AppSpacing.xs);
      expect(heading(tester).right, previous.left - AppSpacing.sm);
      expect(previous.center.dy, heading(tester).center.dy);
      expect(next.center.dy, heading(tester).center.dy);
    }

    void expectBelowTheName(WidgetTester tester) {
      final previous = tester.getRect(find.byKey(_previous));
      final next = tester.getRect(find.byKey(_next));
      expect(heading(tester).left, month(tester).left + AppSpacing.xs);
      expect(heading(tester).width, inner);
      expect(previous.top, heading(tester).bottom + AppSpacing.sm);
      expect(next.top, previous.top);
      expect(previous.right, next.left - AppSpacing.sm);
      expect(next.right, month(tester).right);
      expect(previous.size, const Size.square(AppSizes.floatButton));
      expect(next.size, const Size.square(AppSizes.floatButton));
    }

    _widgets('keeps the buttons beside the name at the default scale', (
      tester,
    ) async {
      for (final name in months) {
        await pump(tester, name, textScale: 1);

        expectBesideTheName(tester);
        expect(shrink(tester, name), 1, reason: name);
        expect(lines(tester, name), 1, reason: name);
      }
    });

    _widgets('is never cut inside a word at text scale 2.0, in English and '
        'Spanish', (tester) async {
      for (final name in months) {
        await pump(tester, name);

        expect(tester.takeException(), isNull, reason: name);
        expectNoMidWordBreaks(tester, find.text(name), reason: name);
        expect(lines(tester, name), 1, reason: name);
        expect(
          tester.getRect(find.text(name)).width,
          lessThanOrEqualTo(inner + 0.01),
          reason: name,
        );
      }
    });

    _widgets('shrinks only a word wider than its own row, just enough to fill '
        'it', (tester) async {
      for (final name in ['September', 'septiembre']) {
        await pump(tester, name);

        expectBelowTheName(tester);
        expect(shrink(tester, name), lessThan(1), reason: name);
        expect(
          tester.getRect(find.text(name)).width,
          moreOrLessEquals(inner, epsilon: 1),
          reason: name,
        );
        expect(tester.getRect(find.text('2026')).height, greaterThan(0));
        expect(
          tester.getRect(find.text('2026')).top,
          moreOrLessEquals(tester.getRect(find.text(name)).bottom),
        );
      }
    });

    _widgets('gives a word that only fits on its own row that row, at its '
        'full size', (tester) async {
      await pump(tester, 'August');

      expectBelowTheName(tester);
      expect(shrink(tester, 'August'), 1);
    });

    _widgets('leaves a short name beside the buttons at text scale 2.0', (
      tester,
    ) async {
      await pump(tester, 'May');

      expectBesideTheName(tester);
      expect(shrink(tester, 'May'), 1);
    });

    _widgets('wraps a name of several words between them', (tester) async {
      await pump(tester, 'May and June');

      expectNoMidWordBreaks(tester, find.text('May and June'));
      expect(lines(tester, 'May and June'), greaterThan(1));
      expect(shrink(tester, 'May and June'), 1);
    });

    _widgets('reads the name, then previous, then next with the buttons below, '
        'and mirrors in right to left', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, 'septiembre', direction: TextDirection.rtl);

      expect(semanticsLabels(tester).take(3), [
        'septiembre\n2026',
        'Previous month',
        'Next month',
      ]);
      expect(
        tester.getSemantics(find.byKey(const Key('calendar.title'))),
        isSemantics(label: 'septiembre\n2026', isHeader: true),
      );
      final previous = tester.getRect(find.byKey(_previous));
      final next = tester.getRect(find.byKey(_next));
      expect(heading(tester).right, month(tester).right - AppSpacing.xs);
      expect(
        tester.getRect(find.text('septiembre')).right,
        heading(tester).right,
      );
      expect(next.left, month(tester).left);
      expect(previous.left, next.right + AppSpacing.sm);
      expect(previous.top, greaterThan(heading(tester).bottom));
      handle.dispose();
    });

    _widgets('can be measured by intrinsic sizing with a shrunk name', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0]) {
        await pump(tester, 'septiembre', textScale: scale);
        final box = tester.renderObject<RenderBox>(find.byType(CalendarMonth));

        expect(box.getMinIntrinsicHeight(width), box.size.height);
        expect(
          box.getDryLayout(const BoxConstraints.tightFor(width: width)),
          box.size,
        );
      }
    });
  });

  group('right to left', () {
    _widgets('mirrors the columns: the first weekday at the right', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _month(view: _view(ribbons: _ribbons)),
          direction: TextDirection.rtl,
        ),
      );

      expect(
        tester.getCenter(_day(_dates[7])).dx,
        greaterThan(tester.getCenter(_day(_dates[8])).dx),
      );
      expect(_painter(tester, '2026-11-02').textDirection, TextDirection.rtl);
    });
  });

  group('asserts', () {
    final cases = <String, CalendarMonthView>{
      'seven weekdays': _view(weekdays: _weekdays.sublist(1)),
      'whole weeks': _view(days: _days().sublist(1)),
      'some days': _view(days: const []),
      'dates in order': _view(days: _days().reversed.toList()),
      'ribbons in the weeks': _view(
        ribbons: const [
          CalendarMonthRibbon(
            week: 2,
            start: 0,
            end: 0,
            lane: 0,
            kind: CalendarEventKind.other,
          ),
        ],
      ),
      'ribbons apart in a lane': _view(
        ribbons: const [
          _overnight,
          CalendarMonthRibbon(
            week: 1,
            start: 5,
            end: 6,
            lane: 0,
            kind: CalendarEventKind.visit,
          ),
        ],
      ),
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
