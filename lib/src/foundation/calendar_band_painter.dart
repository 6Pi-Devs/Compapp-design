import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One mark of the band of a week of the month grid, its colours resolved: a
/// ribbon from column [start] to column [end] in [lane], or a dot in column
/// [start] when [dot]. [continuesBefore] and [continuesAfter] flatten the
/// start and the end of a ribbon.
@immutable
class CalendarBandMark {
  const new({
    required this.start,
    required this.end,
    required this.lane,
    required this.fill,
    required this.edge,
    this.dot = false,
    this.continuesBefore = false,
    this.continuesAfter = false,
  });

  final int start;
  final int end;
  final int lane;
  final Color fill;
  final Color edge;
  final bool dot;
  final bool continuesBefore;
  final bool continuesAfter;

  @override
  bool operator ==(Object other) =>
      other is CalendarBandMark &&
      other.start == start &&
      other.end == end &&
      other.lane == lane &&
      other.fill == fill &&
      other.edge == edge &&
      other.dot == dot &&
      other.continuesBefore == continuesBefore &&
      other.continuesAfter == continuesAfter;

  @override
  int get hashCode => Object.hash(
    start,
    end,
    lane,
    fill,
    edge,
    dot,
    continuesBefore,
    continuesAfter,
  );
}

/// Paints the marks of one week into its band (`AppSizes.calendarBand` tall,
/// as wide as the seven columns of the week): each ribbon a rounded bar
/// `AppSizes.calendarRibbon` tall in its lane, inset by `AppSpacing.xs` from
/// the edges of its first and last column where the event starts and ends
/// and running to the edge of the column where it goes on, each dot a circle
/// `AppSizes.calendarMarker` wide at the centre of its column. Both have a
/// hairline edge. Marks in a lane past [lanes] are not painted. Columns run
/// from the left, or from the right in right-to-left.
///
/// It holds no clock and paints only when its marks change: once per month.
class CalendarBandPainter extends CustomPainter {
  const new({required this.marks, required this.textDirection});

  /// How many lanes the band holds: a lane is a ribbon and a hairline.
  static const int lanes = 2;

  /// The columns of a week.
  static const int columns = 7;

  final List<CalendarBandMark> marks;
  final TextDirection textDirection;

  /// The height of a lane.
  static double get lanePitch => AppSizes.calendarBand / lanes;

  /// The top of a ribbon in [lane], centred in its lane.
  static double laneTop(int lane) =>
      lane * lanePitch + (lanePitch - AppSizes.calendarRibbon) / 2;

  /// The left and right edges of the columns [start] to [end] of a week
  /// [width] wide, mirrored in right-to-left.
  static ({double left, double right}) columnSpan(
    int start,
    int end,
    double width,
    TextDirection textDirection,
  ) {
    final column = width / columns;
    final from = start * column;
    final to = (end + 1) * column;
    return switch (textDirection) {
      TextDirection.ltr => (left: from, right: to),
      TextDirection.rtl => (left: width - to, right: width - from),
    };
  }

  /// The box of a ribbon: its columns, inset by `AppSpacing.xs` at each end
  /// that is not flat, in its lane.
  static Rect ribbonRect(
    CalendarBandMark mark,
    double width,
    TextDirection textDirection,
  ) {
    final span = columnSpan(mark.start, mark.end, width, textDirection);
    final startInset = mark.continuesBefore ? 0.0 : AppSpacing.xs;
    final endInset = mark.continuesAfter ? 0.0 : AppSpacing.xs;
    final ltr = textDirection == TextDirection.ltr;
    final top = laneTop(mark.lane);
    return Rect.fromLTRB(
      span.left + (ltr ? startInset : endInset),
      top,
      span.right - (ltr ? endInset : startInset),
      top + AppSizes.calendarRibbon,
    );
  }

  /// The centre of a dot: the centre of its column, in the middle of its
  /// lane.
  static Offset dotCenter(
    CalendarBandMark mark,
    double width,
    TextDirection textDirection,
  ) {
    final span = columnSpan(mark.start, mark.start, width, textDirection);
    return Offset(
      (span.left + span.right) / 2,
      mark.lane * lanePitch + lanePitch / 2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.hairline;
    // The edge is drawn inside the shape, as a CSS border of box-sizing
    // border-box.
    const half = AppSizes.hairline / 2;
    for (final mark in marks) {
      if (mark.lane >= lanes) continue;
      fill.color = mark.fill;
      edge.color = mark.edge;
      if (mark.dot) {
        final center = dotCenter(mark, size.width, textDirection);
        const radius = AppSizes.calendarMarker / 2;
        canvas
          ..drawCircle(center, radius, fill)
          ..drawCircle(center, radius - half, edge);
        continue;
      }
      final rect = ribbonRect(mark, size.width, textDirection);
      final ltr = textDirection == TextDirection.ltr;
      final round = Radius.circular(rect.height / 2);
      final roundLeft = !(ltr ? mark.continuesBefore : mark.continuesAfter);
      final roundRight = !(ltr ? mark.continuesAfter : mark.continuesBefore);
      final shape = RRect.fromRectAndCorners(
        rect,
        topLeft: roundLeft ? round : Radius.zero,
        bottomLeft: roundLeft ? round : Radius.zero,
        topRight: roundRight ? round : Radius.zero,
        bottomRight: roundRight ? round : Radius.zero,
      );
      canvas
        ..drawRRect(shape, fill)
        ..drawRRect(shape.deflate(half), edge);
    }
  }

  @override
  bool shouldRepaint(CalendarBandPainter oldDelegate) =>
      oldDelegate.textDirection != textDirection ||
      !listEquals(oldDelegate.marks, marks);
}
