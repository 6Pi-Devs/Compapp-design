import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_atlas.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_outline_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(328, 260);
const _pixelRatio = 2.0;

MemberView _member(String id, int joinOrder) => MemberView(
  id: id,
  name: id,
  initials: id.substring(0, 1).toUpperCase(),
  joinOrder: joinOrder,
  semanticLabel: id,
);

GlasshouseBeacon _beacon(String id) => GlasshouseBeacon(
  item: ItemView(id: id, name: id, icon: AppIcons.washer),
  user: _member('bea', 1),
  semanticLabel: id,
  progress: 0.5,
);

List<GlasshouseRoom> _rooms({
  List<MemberView> occupants = const [],
  List<GlasshouseBeacon> beacons = const [],
}) => [
  GlasshouseRoom(
    room: const RoomView(id: 'b', name: 'b'),
    kind: GlasshouseRoomKind.bedroom,
    semanticLabel: 'b',
    occupants: occupants,
    glow: occupants.isNotEmpty,
  ),
  GlasshouseRoom(
    room: const RoomView(id: 'k', name: 'k'),
    kind: GlasshouseRoomKind.kitchen,
    semanticLabel: 'k',
    beacons: beacons,
  ),
];

/// A painter for a bedroom with [occupants] and a kitchen running [beacons],
/// at the time of [clock].
GlasshouseLifePainter _painter({
  List<MemberView> occupants = const [],
  List<GlasshouseBeacon> beacons = const [],
  bool reduced = false,
  Duration clock = Duration.zero,
}) {
  final rooms = _rooms(occupants: occupants, beacons: beacons);
  final plan = GlasshousePlan.pack(rooms);
  final scene = GlasshouseScene.of(plan);
  final theme = CompappTheme.light;
  return GlasshouseLifePainter(
    plan: plan,
    scene: scene,
    motion: GlasshouseLifeMotion(GlasshouseLife.of(plan, scene, rooms)),
    outline: GlasshouseOutlineMotion(null),
    clock: ValueNotifier(clock),
    palette: GlasshouseLifePalette.of(
      theme.colorScheme,
      theme.extension<AppColors>()!,
    ),
    atlas: GlasshouseLifeAtlas(),
    pixelRatio: _pixelRatio,
    reduced: reduced,
  );
}

/// What [painter] hands `drawAtlas`: a transform and a colour per picture.
({List<RSTransform> transforms, List<Color> colors})? _frame(
  GlasshouseLifePainter painter,
) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, _size);
  final calls = canvas.invocations
      .where((call) => call.invocation.memberName == #drawAtlas)
      .toList();
  if (calls.isEmpty) return null;
  final [_, transforms, _, colors, blend, _, _] =
      calls.single.invocation.positionalArguments;
  expect(blend, BlendMode.modulate);
  return (
    transforms: transforms as List<RSTransform>,
    colors: colors as List<Color>,
  );
}

void main() {
  group('GlasshouseLifePainter', () {
    test('draws nothing when nobody is home and nothing runs', () {
      expect(_frame(_painter()), isNull);
    });

    test('draws the whole layer in one call: a pool and an orb for each '
        'occupant, a beacon for each item, the lit windows', () {
      final frame = _frame(
        _painter(
          occupants: [_member('ana', 0), _member('bea', 1)],
          beacons: [_beacon('w')],
        ),
      )!;
      expect(frame.transforms, hasLength(2 * 2 + 1 + 1));
    });

    test('draws pictures at the size they were baked, one pixel each', () {
      final frame = _frame(_painter(occupants: [_member('ana', 0)]))!;
      for (final transform in frame.transforms) {
        expect(transform.scos, closeTo(1 / _pixelRatio, 1e-9));
        expect(transform.ssin, 0);
      }
    });

    test('floats orbs and beacons and lets pools breathe over time', () {
      ({List<RSTransform> transforms, List<Color> colors}) at(Duration c) =>
          _frame(
            _painter(
              occupants: [_member('ana', 0)],
              beacons: [_beacon('w')],
              clock: c,
            ),
          )!;

      final rest = at(Duration.zero);
      final up = at(AppMotion.float ~/ 2);
      // Pool, windows, then the orb and the beacon back to front.
      final standing = [2, 3];
      for (final index in standing) {
        final lifted = rest.transforms[index].ty - up.transforms[index].ty;
        expect(lifted, greaterThan(0));
        expect(lifted, lessThanOrEqualTo(AppMotion.floatDistance * 2));
      }
      expect(up.transforms[0].ty, rest.transforms[0].ty);
      expect(rest.colors[0].a, closeTo(AppDecor.housePoolBreathe, 1e-3));
      expect(up.colors[0].a, closeTo(1, 1e-3));
      expect(at(AppMotion.float).transforms[2].ty, rest.transforms[2].ty);
    });

    test('holds still under reduce motion, with pools at full', () {
      ({List<RSTransform> transforms, List<Color> colors}) at(Duration c) =>
          _frame(
            _painter(
              occupants: [_member('ana', 0)],
              beacons: [_beacon('w')],
              reduced: true,
              clock: c,
            ),
          )!;

      final rest = at(Duration.zero);
      final later = at(AppMotion.float ~/ 2);
      expect(
        [for (final t in later.transforms) (t.tx, t.ty)],
        [for (final t in rest.transforms) (t.tx, t.ty)],
      );
      expect([for (final c in later.colors) c.a], everyElement(1));
    });

    test('scales in someone who arrives, and fades them in under reduce '
        'motion', () {
      for (final reduced in [false, true]) {
        final painter = _painter(reduced: reduced);
        final rooms = _rooms(occupants: [_member('ana', 0)]);
        painter.motion.update(
          GlasshouseLife.of(painter.plan, painter.scene, rooms),
          Duration.zero,
          reduced: reduced,
        );
        (painter.clock as ValueNotifier<Duration>).value = const Duration(
          milliseconds: 50,
        );
        final frame = _frame(painter)!;
        final orb = frame.transforms.last;
        if (reduced) {
          expect(orb.scos, closeTo(1 / _pixelRatio, 1e-9));
          expect(frame.colors.last.a, closeTo(1 / 3, 0.01));
        } else {
          expect(orb.scos, inExclusiveRange(0, 1 / _pixelRatio));
          expect(frame.colors.last.a, 1);
        }
      }
    });

    test('staggers the loops of members between float and float-max', () {
      expect(GlasshouseLifePainter.periodOf(0), AppMotion.float);
      expect(GlasshouseLifePainter.periodOf(3), AppMotion.floatMax);
      expect(GlasshouseLifePainter.periodOf(4), AppMotion.float);
      expect(
        GlasshouseLifePainter.periodOf(1),
        allOf(greaterThan(AppMotion.float), lessThan(AppMotion.floatMax)),
      );
    });

    test('bakes its atlas once across frames', () {
      final painter = _painter(occupants: [_member('ana', 0)]);
      for (var frame = 0; frame < 3; frame++) {
        (painter.clock as ValueNotifier<Duration>).value = Duration(
          milliseconds: frame * 16,
        );
        _frame(painter);
      }
      expect(painter.atlas.bakes, 1);
    });

    test('repaints on a new revision of its motion, not on the same one', () {
      final painter = _painter(occupants: [_member('ana', 0)]);
      GlasshouseLifePainter copy() => GlasshouseLifePainter(
        plan: painter.plan,
        scene: painter.scene,
        motion: painter.motion,
        outline: painter.outline,
        clock: painter.clock,
        palette: painter.palette,
        atlas: painter.atlas,
        pixelRatio: painter.pixelRatio,
        reduced: painter.reduced,
      );
      final same = copy();
      expect(same.shouldRepaint(painter), isFalse);

      painter.motion.update(
        GlasshouseLife.empty,
        Duration.zero,
        reduced: false,
      );
      expect(copy().shouldRepaint(same), isTrue);
    });
  });
}
