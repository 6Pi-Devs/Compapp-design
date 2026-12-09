import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_life.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_atlas.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/isometric_projection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

MemberView _member(String id, int joinOrder) => MemberView(
  id: id,
  name: id,
  initials: id.substring(0, 1).toUpperCase(),
  joinOrder: joinOrder,
  semanticLabel: id,
);

GlasshouseBeacon _beacon(String id, {double? progress, bool overdue = false}) =>
    GlasshouseBeacon(
      item: ItemView(id: id, name: id, icon: AppIcons.washer),
      user: _member('bea', 1),
      semanticLabel: id,
      progress: progress,
      overdue: overdue,
    );

GlasshouseLifePalette _palette(ThemeData theme) =>
    GlasshouseLifePalette.of(theme.colorScheme, theme.extension<AppColors>()!);

final GlasshouseLifePalette _light = _palette(CompappTheme.light);

/// A bedroom with [occupants] that glows, and a kitchen running [beacons].
(GlasshousePlan, GlasshouseLife) _home({
  List<MemberView> occupants = const [],
  List<GlasshouseBeacon> beacons = const [],
}) {
  final rooms = [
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
  final plan = GlasshousePlan.pack(rooms);
  return (plan, GlasshouseLife.of(plan, GlasshouseScene.of(plan), rooms));
}

List<RecordedInvocation> _record(
  GlasshousePiece piece,
  GlasshousePlan plan, {
  GlasshouseLifePalette? palette,
}) {
  final canvas = TestRecordingCanvas();
  for (final text in GlasshouseLifeAtlas.paintPiece(
    canvas,
    piece,
    plan: plan,
    pixels: 2,
    palette: palette ?? _light,
  )) {
    text.dispose();
  }
  return canvas.invocations;
}

Iterable<RecordedInvocation> _named(
  List<RecordedInvocation> calls,
  Symbol member,
) => calls.where((call) => call.invocation.memberName == member);

Iterable<Paint> _paints(List<RecordedInvocation> calls) => [
  for (final call in calls)
    for (final argument in call.invocation.positionalArguments)
      if (argument is Paint) argument,
];

void main() {
  group('GlasshouseLifePalette', () {
    test('derives its colours from the theme', () {
      final theme = CompappTheme.light;
      final colors = theme.extension<AppColors>()!;

      expect(_light.lights, colors.lights);
      expect(_light.ember, colors.ember);
      expect(_light.onLight, colors.onLight);
      expect(_light.beacon, theme.colorScheme.surface);
      expect(_light.track, theme.colorScheme.outlineVariant);
      expect(_light.glyph, theme.colorScheme.onSurface);
      expect(
        _light.window,
        colors.glass.withValues(alpha: AppDecor.houseWindowLit),
      );
      expect(_light.lightOf(_member('x', 5)), colors.lightAt(5));
    });

    test('rings an orb in white by day and dimmer at night', () {
      expect(_light.ring, AppShadows.lightHighlight);
      expect(_palette(CompappTheme.dark).ring, AppShadows.lightRingNight);
    });

    test('differs between the themes', () {
      expect(_palette(CompappTheme.dark), isNot(_light));
      expect(_palette(CompappTheme.light), _light);
    });
  });

  group('GlasshousePart', () {
    test('draws an orb with its pool, a beacon and lit windows alone', () {
      final (_, life) = _home(
        occupants: [_member('ana', 0)],
        beacons: [_beacon('w')],
      );
      expect(
        [for (final d in life.dwellers) GlasshousePart.of(d)],
        [
          [GlasshousePart.windows],
          [GlasshousePart.pool, GlasshousePart.orb],
          [GlasshousePart.beacon],
        ],
      );
    });
  });

  group('GlasshouseLifeAtlas.paintPiece', () {
    final (plan, life) = _home(
      occupants: [_member('ana', 0)],
      beacons: [
        _beacon('w', progress: 0.25),
        _beacon('o', overdue: true),
        _beacon('d'),
      ],
    );
    final orb = life.dwellers.whereType<GlasshouseOrb>().single;
    final glow = life.dwellers.whereType<GlasshouseGlow>().single;
    final [running, late, open] = life.dwellers
        .whereType<GlasshouseBeaconSpot>()
        .toList();

    test('uses no saveLayer and no blur', () {
      for (final dweller in life.dwellers) {
        for (final part in GlasshousePart.of(dweller)) {
          final calls = _record((dweller, part), plan);
          expect(
            calls.map((call) => call.invocation.memberName),
            isNot(contains(#saveLayer)),
          );
          for (final paint in _paints(calls)) {
            expect(paint.maskFilter, isNull);
            expect(paint.imageFilter, isNull);
          }
        }
      }
    });

    test('draws a pool as a gradient clipped to its room', () {
      final calls = _record((orb, GlasshousePart.pool), plan);
      expect(_named(calls, #clipRRect), hasLength(1));
      final circle = _named(calls, #drawCircle).single.invocation;
      expect(circle.positionalArguments[1], GlasshouseLife.poolRadius);
      expect((circle.positionalArguments[2] as Paint).shader, isNotNull);
    });

    test('draws an orb as a glow, a disc, a ring and the initials', () {
      final calls = _record((orb, GlasshousePart.orb), plan);
      expect(_named(calls, #drawCircle), hasLength(3));
      expect(_named(calls, #drawParagraph), hasLength(1));
    });

    test('lights the windows of the room in the white of glass', () {
      final calls = _record((glow, GlasshousePart.windows), plan);
      final panes = _named(calls, #drawPath).toList();
      expect(panes, hasLength(glow.windows.length));
      for (final pane in panes) {
        expect(
          (pane.invocation.positionalArguments[1] as Paint).color,
          isSameColorAs(_light.window),
        );
      }
    });

    test('rings a beacon by its progress in the light of who started it', () {
      final calls = _record((running, GlasshousePart.beacon), plan);
      final arc = _named(calls, #drawArc).single.invocation;

      expect(arc.positionalArguments[2], closeTo(math.pi / 2, 1e-9));
      expect(
        (arc.positionalArguments[4] as Paint).color,
        isSameColorAs(_light.lights[1]),
      );
      // Disc and track; the glyph.
      expect(_named(calls, #drawCircle), hasLength(2));
      expect(_named(calls, #drawPath), hasLength(1));
    });

    test('rings an overdue beacon all round in ember, with a glow', () {
      final calls = _record((late, GlasshousePart.beacon), plan);
      final arc = _named(calls, #drawArc).single.invocation;

      expect(arc.positionalArguments[2], closeTo(2 * math.pi, 1e-9));
      expect(
        (arc.positionalArguments[4] as Paint).color,
        isSameColorAs(_light.ember),
      );
      expect(_named(calls, #drawCircle), hasLength(3));
    });

    test('draws a beacon with no usual duration without an arc', () {
      final calls = _record((open, GlasshousePart.beacon), plan);
      expect(_named(calls, #drawArc), isEmpty);
    });
  });

  group('GlasshouseLifeAtlas.of', () {
    test('has a cell for every piece, none overlapping', () {
      final (plan, life) = _home(
        occupants: [_member('ana', 0), _member('bea', 1)],
        beacons: [_beacon('w'), _beacon('o', overdue: true)],
      );
      final atlas = GlasshouseLifeAtlas();
      final (image, cells) = atlas.of(
        life.dwellers,
        plan: plan,
        pixels: 2,
        palette: _light,
      );

      final pieces = [
        for (final dweller in life.dwellers)
          for (final part in GlasshousePart.of(dweller)) (dweller, part),
      ];
      expect(cells.keys, unorderedEquals(pieces));
      final sources = [for (final cell in cells.values) cell.source];
      final everything =
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
      for (final (index, source) in sources.indexed) {
        expect(everything.inflate(1e-9).contains(source.bottomRight), isTrue);
        for (final other in sources.skip(index + 1)) {
          expect(source.overlaps(other), isFalse);
        }
      }
      atlas.dispose();
    });

    test('draws once for the same dwellers, size and palette', () {
      final (plan, life) = _home(occupants: [_member('ana', 0)]);
      final atlas = GlasshouseLifeAtlas();
      final (first, _) = atlas.of(
        life.dwellers,
        plan: plan,
        pixels: 2,
        palette: _light,
      );
      final (again, _) = atlas.of(
        [...life.dwellers],
        plan: plan,
        pixels: 2,
        palette: _light,
      );
      expect(again, same(first));
      expect(atlas.bakes, 1);

      atlas.of(life.dwellers, plan: plan, pixels: 3, palette: _light);
      expect(atlas.bakes, 2);
      atlas.of(
        life.dwellers,
        plan: plan,
        pixels: 3,
        palette: _palette(CompappTheme.dark),
      );
      expect(atlas.bakes, 3);
      final (_, more) = _home(occupants: [_member('ana', 0), _member('b', 1)]);
      atlas.of(
        more.dwellers,
        plan: plan,
        pixels: 3,
        palette: _palette(CompappTheme.dark),
      );
      expect(atlas.bakes, 4);

      atlas.dispose();
      expect(
        () => atlas.of(life.dwellers, plan: plan, pixels: 2, palette: _light),
        throwsAssertionError,
      );
    });

    test('anchors an orb and a beacon over their spot, a pool on it', () {
      final (_, life) = _home(
        occupants: [_member('ana', 0)],
        beacons: [_beacon('w')],
      );
      const unit = IsometricProjection();
      final orb = life.dwellers.whereType<GlasshouseOrb>().single;
      final beacon = life.dwellers.whereType<GlasshouseBeaconSpot>().single;

      expect(
        GlasshouseLifeAtlas.anchorOf((orb, GlasshousePart.orb), orb.spot),
        unit.project(orb.spot, height: GlasshouseLife.orbLift),
      );
      expect(
        GlasshouseLifeAtlas.anchorOf((orb, GlasshousePart.pool), orb.spot),
        unit.project(orb.spot),
      );
      expect(
        GlasshouseLifeAtlas.anchorOf((
          beacon,
          GlasshousePart.beacon,
        ), beacon.spot),
        unit.project(beacon.spot, height: GlasshouseLife.beaconLift),
      );
    });

    test('bounds a pool by the floor square around it, projected', () {
      final (_, life) = _home(occupants: [_member('ana', 0)]);
      final orb = life.dwellers.whereType<GlasshouseOrb>().single;
      final bounds = GlasshouseLifeAtlas.boundsOf((orb, GlasshousePart.pool));
      const unit = IsometricProjection();
      const r = GlasshouseLife.poolRadius;
      for (final corner in const [
        Offset(r, -r),
        Offset(-r, r),
        Offset(r, r),
        Offset(-r, -r),
      ]) {
        expect(bounds.inflate(1e-9).contains(unit.project(corner)), isTrue);
      }
    });
  });
}
