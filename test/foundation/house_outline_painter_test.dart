import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/house_outline_painter.dart';
import 'package:compapp_design/src/foundation/wireframe_house.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _stroke = Color(0xFF5B36F0);
const _face = Color(0x47FFFFFF);
const _floor = Color(0x66FFFFFF);
const _scan = Color(0x295B36F0);
const _size = Size(344, 260);

HouseOutlinePainter _painter({
  double march = 0,
  ValueListenable<double>? scan = const AlwaysStoppedAnimation(0),
}) {
  return HouseOutlinePainter(
    house: WireframeHouse.preset,
    march: AlwaysStoppedAnimation(march),
    scan: scan,
    strokeColor: _stroke,
    faceColor: _face,
    floorColor: _floor,
    scanColor: _scan,
  );
}

List<RecordedInvocation> _record(HouseOutlinePainter painter) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, _size);
  return canvas.invocations;
}

Iterable<Paint> _paints(List<RecordedInvocation> calls, Symbol member) => [
  for (final call in calls)
    if (call.invocation.memberName == member)
      call.invocation.positionalArguments.last as Paint,
];

/// The bounds of every dash path, which move when the dashes march.
List<Rect> _dashBounds(List<RecordedInvocation> calls) => [
  for (final call in calls)
    if (call.invocation.memberName == #drawPath &&
        (call.invocation.positionalArguments[1] as Paint).style ==
            PaintingStyle.stroke)
      (call.invocation.positionalArguments[0] as Path).getBounds(),
];

void main() {
  group('HouseOutlinePainter', () {
    const house = WireframeHouse.preset;
    final faceCount = (house.under.length + house.over.length) * 3;
    final shapes = faceCount + house.floors.length;

    test('fills and dashes every face and floor, back to front', () {
      final calls = _record(_painter());
      final fills = _paints(
        calls,
        #drawPath,
      ).where((p) => p.style == PaintingStyle.fill).toList();
      final strokes = _paints(
        calls,
        #drawPath,
      ).where((p) => p.style == PaintingStyle.stroke).toList();

      expect(fills, hasLength(shapes));
      expect(strokes, hasLength(shapes));
      expect(
        fills.where((p) => p.color.toARGB32() == _face.toARGB32()),
        hasLength(faceCount),
      );
      expect(
        fills.where((p) => p.color.toARGB32() == _floor.toARGB32()),
        hasLength(8),
      );
      expect(
        strokes.map((p) => p.color.toARGB32()),
        everyElement(_stroke.toARGB32()),
      );
      expect(strokes.first.strokeWidth, closeTo(AppSizes.wireStroke, 1e-6));
      expect(strokes.first.strokeJoin, StrokeJoin.round);
    });

    test('draws the floors and the band under the floor transform', () {
      final calls = _record(_painter());
      final members = calls.map((c) => c.invocation.memberName).toList();
      final transform = members.indexOf(#transform);
      final restore = members.lastIndexOf(#restore);
      final band = members.indexOf(#drawRect);

      expect(transform, greaterThan(0));
      expect(band, inInclusiveRange(transform, restore));
      expect(
        (calls[band].invocation.positionalArguments[1] as Paint).color
            .toARGB32(),
        _scan.toARGB32(),
      );
    });

    test('a null scan draws no band', () {
      final calls = _record(_painter(scan: null));

      expect(calls.where((c) => c.invocation.memberName == #drawRect), isEmpty);
    });

    test('the band crosses the scan area from left to right', () {
      Rect band(double at) {
        final calls = _record(_painter(scan: AlwaysStoppedAnimation(at)));
        return calls
                .firstWhere((c) => c.invocation.memberName == #drawRect)
                .invocation
                .positionalArguments[0]
            as Rect;
      }

      expect(band(0).left, house.scanArea.left);
      expect(band(1).right, house.scanArea.right);
      expect(band(0.5).width, house.scanBandWidth);
    });

    test('the dashes march two periods per loop', () {
      final start = _dashBounds(_record(_painter()));

      expect(_dashBounds(_record(_painter(march: 0.2))), isNot(start));
      expect(_dashBounds(_record(_painter(march: 0.5))), start);
      expect(_dashBounds(_record(_painter(march: 1))), start);
    });

    test('dashes cover half of each outline', () {
      final painter = _painter();
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, _size);
      final dashes =
          canvas.invocations
                  .where(
                    (c) =>
                        c.invocation.memberName == #drawPath &&
                        (c.invocation.positionalArguments[1] as Paint).style ==
                            PaintingStyle.stroke,
                  )
                  .first
                  .invocation
                  .positionalArguments[0]
              as Path;
      final outline =
          canvas.invocations
                  .firstWhere((c) => c.invocation.memberName == #drawPath)
                  .invocation
                  .positionalArguments[0]
              as Path;
      double length(Path path) =>
          path.computeMetrics().fold(0, (sum, m) => sum + m.length);

      expect(
        length(dashes) / length(outline),
        closeTo(
          AppSizes.wireDash / (AppSizes.wireDash + AppSizes.wireDashGap),
          0.1,
        ),
      );
    });

    test('repaints when the march or the scan changes', () {
      final march = ValueNotifier<double>(0);
      final scan = ValueNotifier<double>(0);
      final painter = HouseOutlinePainter(
        house: house,
        march: march,
        scan: scan,
        strokeColor: _stroke,
        faceColor: _face,
        floorColor: _floor,
        scanColor: _scan,
      );
      var repaints = 0;
      void listener() => repaints++;
      painter.addListener(listener);

      march.value = 0.5;
      scan.value = 0.5;

      expect(repaints, 2);
      painter.removeListener(listener);
      march.dispose();
      scan.dispose();
    });

    test('draws nothing at an empty size', () {
      final canvas = TestRecordingCanvas();
      _painter().paint(canvas, Size.zero);

      expect(canvas.invocations, isEmpty);
    });

    test('shouldRepaint follows its inputs', () {
      final painter = _painter();

      expect(painter.shouldRepaint(painter), isFalse);
      expect(_painter().shouldRepaint(painter), isTrue);
    });
  });
}
