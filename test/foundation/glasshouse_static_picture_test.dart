import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/foundation/glasshouse_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(328, 260);

GlasshouseScene _scene(List<GlasshouseRoomKind> kinds) => GlasshouseScene.of(
  GlasshousePlan.pack([
    for (final (index, kind) in kinds.indexed)
      GlasshouseRoom(
        room: RoomView(id: 'r$index', name: 'r$index'),
        kind: kind,
        semanticLabel: 'r$index',
      ),
  ]),
);

GlasshousePalette _palette(ThemeData theme) =>
    GlasshousePalette.of(theme.colorScheme, theme.extension<AppColors>()!);

final GlasshouseScene _reference = _scene(const [
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bathroom,
  GlasshouseRoomKind.kitchen,
  GlasshouseRoomKind.livingRoom,
]);

List<RecordedInvocation> _record(GlasshouseStaticPicture picture) {
  final canvas = TestRecordingCanvas();
  picture.paint(canvas, _size);
  return canvas.invocations;
}

Iterable<Paint> _paints(List<RecordedInvocation> calls) => [
  for (final call in calls)
    for (final argument in call.invocation.positionalArguments)
      if (argument is Paint) argument,
];

void main() {
  group('GlasshousePalette', () {
    final light = _palette(CompappTheme.light);
    final dark = _palette(CompappTheme.dark);

    test('derives every colour from the theme', () {
      final scheme = CompappTheme.light.colorScheme;
      final colors = CompappTheme.light.extension<AppColors>()!;

      expect(light.structure, scheme.surface);
      expect(light.slab, scheme.surface.withValues(alpha: AppDecor.houseSlab));
      expect(
        light.floor,
        scheme.surface.withValues(alpha: AppDecor.houseFloor),
      );
      expect(light.glow, colors.irisDeep.withValues(alpha: AppDecor.houseGlow));
      expect(
        light.window,
        scheme.onSurface.withValues(alpha: AppDecor.houseWindow),
      );
      expect(light.sky, colors.airSky.withValues(alpha: AppDecor.houseSky));
      expect(
        light.wallBottom,
        colors.airLilac.withValues(alpha: AppDecor.houseWallBottom),
      );
      expect(light.shade, scheme.primary);
    });

    test('has a colour for every kind of furniture', () {
      expect(light.furniture.keys, unorderedEquals(FurnitureKind.values));
      expect(dark.furniture.keys, unorderedEquals(FurnitureKind.values));
    });

    test('draws white edges in both themes', () {
      for (final palette in [light, dark]) {
        expect(
          palette.edge,
          isSameColorAs(Colors.white.withValues(alpha: AppDecor.houseEdge)),
        );
      }
    });

    test('shades the front face more than the side face, with iris', () {
      final top = light.structure;
      expect(
        light.front(top),
        Color.alphaBlend(
          light.shade.withValues(alpha: AppDecor.houseFront),
          top,
        ),
      );
      expect(
        light.side(top),
        Color.alphaBlend(
          light.shade.withValues(alpha: AppDecor.houseSide),
          top,
        ),
      );
      // Darker on white means a smaller luminance.
      expect(
        light.front(top).computeLuminance(),
        lessThan(light.side(top).computeLuminance()),
      );
    });

    test('is equal for the same theme and differs between themes', () {
      expect(_palette(CompappTheme.light), light);
      expect(_palette(CompappTheme.light).hashCode, light.hashCode);
      expect(dark, isNot(light));
    });
  });

  group('GlasshouseStaticPicture', () {
    test('records once per size and pixel ratio and keeps the image', () {
      final picture = GlasshouseStaticPicture(
        scene: _reference,
        palette: _palette(CompappTheme.light),
      );
      addTearDown(picture.dispose);

      final first = picture.imageFor(_size, 2);
      expect(picture.imageFor(_size, 2), same(first));
      expect(picture.recordings, 1);
      expect((first.width, first.height), (656, 520));

      final wider = picture.imageFor(const Size(400, 320), 2);
      expect(wider, isNot(same(first)));
      expect(picture.recordings, 2);
      expect(first.debugDisposed, isTrue);

      final sharper = picture.imageFor(const Size(400, 320), 3);
      expect((sharper.width, sharper.height), (1200, 960));
      expect(picture.recordings, 3);
    });

    test('releases its image once disposed, and cannot be used again', () {
      final picture = GlasshouseStaticPicture(
        scene: _reference,
        palette: _palette(CompappTheme.light),
      );
      final image = picture.imageFor(_size, 1);
      picture.dispose();

      expect(image.debugDisposed, isTrue);
      expect(() => picture.imageFor(_size, 1), throwsAssertionError);
    });

    test('uses no saveLayer and no blur', () {
      final calls = _record(
        GlasshouseStaticPicture(
          scene: _reference,
          palette: _palette(CompappTheme.light),
        ),
      );

      expect(
        calls.map((call) => call.invocation.memberName),
        isNot(contains(#saveLayer)),
      );
      for (final paint in _paints(calls)) {
        expect(paint.maskFilter, isNull);
        expect(paint.imageFilter, isNull);
      }
    });

    test('draws the slab, walls, panes, floors and every box', () {
      final palette = _palette(CompappTheme.light);
      final calls = _record(
        GlasshouseStaticPicture(scene: _reference, palette: palette),
      );
      Iterable<RecordedInvocation> named(Symbol member) =>
          calls.where((call) => call.invocation.memberName == member);

      // Three faces of the slab, of each wall and of each box, and a pane
      // per window, each filled and edged.
      final faces =
          3 * (3 + _reference.boxes.length) + _reference.windows.length;
      expect(named(#drawPath), hasLength(2 * faces));
      // The hall and every floor, filled and edged, then the runner.
      expect(named(#drawRRect), hasLength(2 * (1 + 6) + 1));
      // The glow.
      expect(named(#drawCircle), hasLength(1));
      final fills = [
        for (final call in named(#drawPath))
          (call.invocation.positionalArguments[1] as Paint).color.toARGB32(),
      ];
      expect(fills, contains(palette.window.toARGB32()));
      expect(fills, contains(palette.sky.toARGB32()));
      expect(fills, contains(palette.furniture[FurnitureKind.bed]!.toARGB32()));
    });

    test('draws nothing for an empty scene or an empty size', () {
      final palette = _palette(CompappTheme.light);
      final empty = TestRecordingCanvas();
      GlasshouseStaticPicture(
        scene: GlasshouseScene.empty,
        palette: palette,
      ).paint(empty, _size);
      final flat = TestRecordingCanvas();
      GlasshouseStaticPicture(
        scene: _reference,
        palette: palette,
      ).paint(flat, Size.zero);

      expect(empty.invocations, isEmpty);
      expect(flat.invocations, isEmpty);
    });
  });

  group('GlasshouseStaticPainter', () {
    test('draws the kept image and repaints only when it changes', () {
      final picture = GlasshouseStaticPicture(
        scene: _reference,
        palette: _palette(CompappTheme.light),
      );
      addTearDown(picture.dispose);
      final painter = GlasshouseStaticPainter(picture, pixelRatio: 2);
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, _size);

      final [draw] = canvas.invocations;
      expect(draw.invocation.memberName, #drawImageRect);
      expect(
        draw.invocation.positionalArguments[0],
        same(picture.imageFor(_size, 2)),
      );
      expect(draw.invocation.positionalArguments[2], Offset.zero & _size);
      expect(
        painter.shouldRepaint(GlasshouseStaticPainter(picture, pixelRatio: 2)),
        isFalse,
      );
      expect(
        painter.shouldRepaint(GlasshouseStaticPainter(picture, pixelRatio: 3)),
        isTrue,
      );
      final other = GlasshouseStaticPicture(
        scene: _reference,
        palette: _palette(CompappTheme.dark),
      );
      addTearDown(other.dispose);
      expect(
        painter.shouldRepaint(GlasshouseStaticPainter(other, pixelRatio: 2)),
        isTrue,
      );
    });
  });
}
