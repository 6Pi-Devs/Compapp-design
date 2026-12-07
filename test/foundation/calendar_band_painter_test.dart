import 'package:compapp_design/src/foundation/calendar_band_painter.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _fill = Color(0xFF2CCFBB);
const _edge = Color(0xFF279693);
const _week = 280.0;

CalendarBandMark _mark({
  int start = 1,
  int end = 3,
  int lane = 0,
  bool dot = false,
  bool continuesBefore = false,
  bool continuesAfter = false,
}) => CalendarBandMark(
  start: start,
  end: end,
  lane: lane,
  fill: _fill,
  edge: _edge,
  dot: dot,
  continuesBefore: continuesBefore,
  continuesAfter: continuesAfter,
);

void main() {
  group('lanes', () {
    test('fit the band: a ribbon and a hairline each', () {
      expect(
        CalendarBandPainter.lanes *
            (AppSizes.calendarRibbon + AppSizes.hairline),
        lessThanOrEqualTo(AppSizes.calendarBand),
      );
      expect(CalendarBandPainter.lanePitch, AppSizes.calendarBand / 2);
    });

    test('a ribbon is centred in its lane, one under the other', () {
      expect(CalendarBandPainter.laneTop(0), 0.5);
      expect(CalendarBandPainter.laneTop(1), 8.5);
      expect(
        CalendarBandPainter.laneTop(1) + AppSizes.calendarRibbon,
        lessThanOrEqualTo(AppSizes.calendarBand),
      );
    });
  });

  group('columns', () {
    test('run from the left in left-to-right', () {
      expect(CalendarBandPainter.columnSpan(0, 0, _week, TextDirection.ltr), (
        left: 0.0,
        right: 40.0,
      ));
      expect(CalendarBandPainter.columnSpan(2, 4, _week, TextDirection.ltr), (
        left: 80.0,
        right: 200.0,
      ));
    });

    test('run from the right in right-to-left', () {
      expect(CalendarBandPainter.columnSpan(0, 0, _week, TextDirection.rtl), (
        left: 240.0,
        right: 280.0,
      ));
      expect(CalendarBandPainter.columnSpan(2, 4, _week, TextDirection.rtl), (
        left: 80.0,
        right: 200.0,
      ));
      expect(CalendarBandPainter.columnSpan(0, 6, _week, TextDirection.rtl), (
        left: 0.0,
        right: _week,
      ));
    });
  });

  group('ribbon box', () {
    test('is inset at the ends where the event starts and ends', () {
      expect(
        CalendarBandPainter.ribbonRect(_mark(), _week, TextDirection.ltr),
        const Rect.fromLTWH(
          40 + AppSpacing.xs,
          0.5,
          120 - 2 * AppSpacing.xs,
          AppSizes.calendarRibbon,
        ),
      );
    });

    test('runs to the edge of the column where the event goes on', () {
      final both = _mark(continuesBefore: true, continuesAfter: true);
      expect(
        CalendarBandPainter.ribbonRect(both, _week, TextDirection.ltr),
        const Rect.fromLTWH(40, 0.5, 120, AppSizes.calendarRibbon),
      );
      final before = _mark(continuesBefore: true, lane: 1);
      expect(
        CalendarBandPainter.ribbonRect(before, _week, TextDirection.ltr),
        const Rect.fromLTRB(40, 8.5, 160 - AppSpacing.xs, 15.5),
      );
    });

    test('mirrors in right-to-left, the flat start at the right', () {
      final before = _mark(continuesBefore: true);
      expect(
        CalendarBandPainter.ribbonRect(before, _week, TextDirection.rtl),
        const Rect.fromLTRB(120 + AppSpacing.xs, 0.5, 240, 7.5),
      );
    });
  });

  group('dot', () {
    test('sits at the centre of its column, in the middle of its lane', () {
      expect(
        CalendarBandPainter.dotCenter(
          _mark(start: 2, end: 2, dot: true),
          _week,
          TextDirection.ltr,
        ),
        const Offset(100, 4),
      );
      expect(
        CalendarBandPainter.dotCenter(
          _mark(start: 0, end: 0, lane: 1, dot: true),
          _week,
          TextDirection.rtl,
        ),
        const Offset(260, 12),
      );
    });
  });

  group('painting', () {
    Future<List<int>> pixels(
      WidgetTester tester,
      List<CalendarBandMark> marks, {
      TextDirection direction = TextDirection.ltr,
    }) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: _week,
              height: AppSizes.calendarBand * 2,
              child: CustomPaint(
                painter: CalendarBandPainter(
                  marks: marks,
                  textDirection: direction,
                ),
              ),
            ),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        return (await image.toByteData())!.buffer.asUint8List();
      });
      return bytes!;
    }

    Color at(List<int> bytes, int x, int y) {
      final i = (y * _week.toInt() + x) * 4;
      return Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
    }

    testWidgets('fills a ribbon and draws its edge inside it', (tester) async {
      final bytes = await pixels(tester, [_mark()]);
      expect(at(bytes, 100, 4), _fill);
      // The lane starts half a pixel down, so the edge blends into the rows
      // around it: darker than the fill, and opaque.
      for (final y in [1, 7]) {
        final pixel = at(bytes, 100, y);
        expect(pixel.g, lessThan(_fill.g), reason: 'row $y');
        expect(pixel.a, greaterThan(0.5), reason: 'row $y');
      }
      expect(at(bytes, 100, 12).a, 0);
      expect(at(bytes, 20, 4).a, 0);
    });

    testWidgets('fills a dot', (tester) async {
      final bytes = await pixels(tester, [_mark(start: 2, end: 2, dot: true)]);
      expect(at(bytes, 100, 4), _fill);
      expect(at(bytes, 92, 4).a, 0);
    });

    testWidgets('leaves out a mark past the lanes', (tester) async {
      final bytes = await pixels(tester, [
        _mark(lane: CalendarBandPainter.lanes),
      ]);
      for (var y = 0; y < AppSizes.calendarBand * 2; y++) {
        expect(at(bytes, 100, y).a, 0, reason: 'row $y');
      }
    });
  });

  group('repaint', () {
    test('only when the marks or the direction change', () {
      final painter = CalendarBandPainter(
        marks: [_mark()],
        textDirection: TextDirection.ltr,
      );
      expect(
        painter.shouldRepaint(
          CalendarBandPainter(
            marks: [_mark()],
            textDirection: TextDirection.ltr,
          ),
        ),
        isFalse,
      );
      expect(
        painter.shouldRepaint(
          CalendarBandPainter(
            marks: [_mark(lane: 1)],
            textDirection: TextDirection.ltr,
          ),
        ),
        isTrue,
      );
      expect(
        painter.shouldRepaint(
          CalendarBandPainter(
            marks: [_mark()],
            textDirection: TextDirection.rtl,
          ),
        ),
        isTrue,
      );
    });
  });
}
