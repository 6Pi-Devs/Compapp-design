import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/host.dart';

const List<GlasshouseRoomKind> _kinds = [
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bedroom,
  GlasshouseRoomKind.bathroom,
  GlasshouseRoomKind.kitchen,
  GlasshouseRoomKind.livingRoom,
];

MemberView _ana() => const MemberView(
  id: 'ana',
  name: 'Ana',
  initials: 'A',
  joinOrder: 0,
  semanticLabel: 'Ana',
);

/// A new view of the home of the artboard on every call, so a rebuild hands
/// the widget equal data in new objects. [name] renames the first room and
/// [occupied] puts Ana in it.
GlasshouseView _view({
  List<GlasshouseRoomKind> kinds = _kinds,
  String name = 'Ana',
  bool occupied = false,
}) {
  return GlasshouseView(
    rooms: [
      for (final (index, kind) in kinds.indexed)
        GlasshouseRoom(
          room: RoomView(id: 'r$index', name: index == 0 ? name : 'r$index'),
          kind: kind,
          semanticLabel: index == 0 ? name : 'r$index',
          glow: index == 0 && occupied,
          occupants: [if (index == 0 && occupied) _ana()],
        ),
    ],
  );
}

GlasshouseStaticPicture _picture(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(Glasshouse),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as GlasshouseStaticPainter).picture;
}

RenderRepaintBoundary _boundary(WidgetTester tester) =>
    tester.renderObject<RenderRepaintBoundary>(
      find.descendant(
        of: find.byType(Glasshouse),
        matching: find.byType(RepaintBoundary),
      ),
    );

void main() {
  group('Glasshouse', () {
    testWidgets('records the picture once and keeps it on an equal rebuild', (
      tester,
    ) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);
      final paints = _boundary(tester).debugSymmetricPaintCount;
      expect(picture.recordings, 1);

      await tester.pumpWidget(host(Glasshouse(view: _view())));

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 1);
      expect(_boundary(tester).debugSymmetricPaintCount, paints);
    });

    testWidgets('keeps the picture when only names or occupants change', (
      tester,
    ) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);
      final paints = _boundary(tester).debugSymmetricPaintCount;

      await tester.pumpWidget(
        host(Glasshouse(view: _view(name: 'Zed', occupied: true))),
      );

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 1);
      expect(_boundary(tester).debugSymmetricPaintCount, paints);
    });

    testWidgets('records again when the plan changes, and disposes the old', (
      tester,
    ) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);

      await tester.pumpWidget(
        host(
          Glasshouse(view: _view(kinds: [..._kinds, GlasshouseRoomKind.other])),
        ),
      );

      final next = _picture(tester);
      expect(next, isNot(same(picture)));
      expect(next.recordings, 1);
      expect(next.scene.floors, hasLength(_kinds.length + 1));
      expect(
        () => picture.imageFor(const Size(10, 10), 1),
        throwsAssertionError,
      );
    });

    testWidgets('records again when the theme changes', (tester) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);

      await tester.pumpWidget(
        host(Glasshouse(view: _view()), theme: CompappTheme.dark),
      );
      await tester.pumpAndSettle();

      final next = _picture(tester);
      expect(next, isNot(same(picture)));
      expect(next.palette, isNot(picture.palette));
      expect(next.scene, same(picture.scene));
    });

    testWidgets('records again when its size changes, and only then', (
      tester,
    ) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);

      await tester.pumpWidget(host(Glasshouse(view: _view()), width: 260));

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 2);
    });

    testWidgets('fills the width it is given and keeps the house in ratio', (
      tester,
    ) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));

      final size = tester.getSize(find.byType(Glasshouse));
      expect(size.width, hostWidth);
      expect(
        size.aspectRatio,
        closeTo(_picture(tester).scene.aspectRatio, 1e-9),
      );
    });

    testWidgets('draws nothing for a home with no rooms', (tester) async {
      await tester.pumpWidget(
        host(const Glasshouse(view: GlasshouseView(rooms: []))),
      );

      expect(tester.getSize(find.byType(Glasshouse)).height, 0);
      expect(
        find.descendant(
          of: find.byType(Glasshouse),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });

    testWidgets('is excluded from semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(Glasshouse(view: _view())));

      final exclude = tester.widget<ExcludeSemantics>(
        find.descendant(
          of: find.byType(Glasshouse),
          matching: find.byType(ExcludeSemantics),
        ),
      );
      expect(exclude.excluding, isTrue);
      expect(find.bySemanticsLabel('Ana'), findsNothing);
      handle.dispose();
    });

    testWidgets('disposes the picture with the widget', (tester) async {
      await tester.pumpWidget(host(Glasshouse(view: _view())));
      final picture = _picture(tester);

      await tester.pumpWidget(host(const SizedBox()));

      expect(
        () => picture.imageFor(const Size(10, 10), 1),
        throwsAssertionError,
      );
    });
  });
}
