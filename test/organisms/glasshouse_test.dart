import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_motion.dart';
import 'package:compapp_design/src/foundation/glasshouse_life_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

final Finder _house = find.byKey(const Key('glasshouse.house'));

/// Lets every spring settle while the house keeps idling, which
/// `pumpAndSettle` would wait on for ever.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
}

/// Makes the test screen tall enough for the house and many chips.
void _tall(WidgetTester tester) {
  addTearDown(tester.view.reset);
  final ratio = tester.view.devicePixelRatio;
  tester.view.physicalSize = const Size(800, 1600) * ratio;
}

Finder _paint<T extends CustomPainter>() => find.descendant(
  of: find.byType(Glasshouse),
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is T,
  ),
);

GlasshouseStaticPicture _picture(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_paint<GlasshouseStaticPainter>()).painter!
            as GlasshouseStaticPainter)
        .picture;

GlasshouseLifePainter _life(WidgetTester tester) =>
    tester.widget<CustomPaint>(_paint<GlasshouseLifePainter>()).painter!
        as GlasshouseLifePainter;

/// The sprites of the animated layer at the time of its clock.
List<GlasshouseLifeSprite> _sprites(WidgetTester tester) {
  final life = _life(tester);
  return life.motion.spritesAt(life.clock.value);
}

/// The boundary right around the static layer, or the animated one with
/// [life].
RenderRepaintBoundary _boundary(WidgetTester tester, {bool life = false}) =>
    tester
            .renderObject(
              life
                  ? _paint<GlasshouseLifePainter>()
                  : _paint<GlasshouseStaticPainter>(),
            )
            .parent!
        as RenderRepaintBoundary;

/// [child] with reduce motion on, as Android's "Remove animations" sets it.
Widget _reduced(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  ),
);

/// Whether anything is ticking or waiting for a frame.
bool _ticking(WidgetTester tester) =>
    tester.binding.transientCallbackCount > 0 ||
    tester.binding.hasScheduledFrame;

/// The home of the artboard with Ana in room [anaIn], or nobody when null.
GlasshouseView _anaIn(int? anaIn) => GlasshouseView(
  rooms: [
    for (final (index, kind) in _kinds.indexed)
      GlasshouseRoom(
        room: RoomView(id: 'r$index', name: 'r$index'),
        kind: kind,
        semanticLabel: 'r$index',
        glow: index == anaIn,
        occupants: [if (index == anaIn) _ana()],
      ),
  ],
);

void main() {
  group('Glasshouse', () {
    testWidgets('records the picture once and keeps it on an equal rebuild', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);
      final paints = _boundary(tester).debugSymmetricPaintCount;
      expect(picture.recordings, 1);

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 1);
      expect(_boundary(tester).debugSymmetricPaintCount, paints);
    });

    testWidgets('keeps the picture when only names or occupants change', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);
      final paints = _boundary(tester).debugSymmetricPaintCount;

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(name: 'Zed', occupied: true),
          ),
        ),
      );

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 1);
      expect(_boundary(tester).debugSymmetricPaintCount, paints);
    });

    testWidgets('records again when the plan changes, and disposes the old', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(kinds: [..._kinds, GlasshouseRoomKind.other]),
          ),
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
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
          theme: CompappTheme.dark,
        ),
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
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
          width: 260,
        ),
      );

      expect(_picture(tester), same(picture));
      expect(picture.recordings, 2);
    });

    testWidgets('fills the width it is given and keeps the house in ratio', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );

      final size = tester.getSize(_house);
      expect(size.width, hostWidth);
      expect(
        size.aspectRatio,
        closeTo(_picture(tester).scene.aspectRatio, 1e-9),
      );
    });

    testWidgets('draws nothing for a home with no rooms', (tester) async {
      await tester.pumpWidget(
        host(
          const Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: GlasshouseView(rooms: []),
          ),
        ),
      );

      expect(tester.getSize(find.byType(Glasshouse)).height, 0);
      expect(_paint<GlasshouseStaticPainter>(), findsNothing);
      expect(_paint<GlasshouseLifePainter>(), findsNothing);
    });

    testWidgets('the house is excluded from semantics', (tester) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );

      final exclude = tester.widget<ExcludeSemantics>(
        find.ancestor(of: _house, matching: find.byType(ExcludeSemantics)),
      );
      expect(exclude.excluding, isTrue);
    });

    testWidgets('disposes the picture with the widget', (tester) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _view(),
          ),
        ),
      );
      final picture = _picture(tester);

      await tester.pumpWidget(host(const SizedBox()));

      expect(
        () => picture.imageFor(const Size(10, 10), 1),
        throwsAssertionError,
      );
    });
    group('animated layer', () {
      testWidgets('repaints its own layer, never the static one', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        final picture = _picture(tester);
        int paints(RenderRepaintBoundary boundary) =>
            boundary.debugSymmetricPaintCount +
            boundary.debugAsymmetricPaintCount;
        final staticPaints = paints(_boundary(tester));
        final lifeAlone = _boundary(
          tester,
          life: true,
        ).debugAsymmetricPaintCount;

        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(
          _boundary(tester, life: true).debugAsymmetricPaintCount,
          lifeAlone + 10,
        );
        expect(paints(_boundary(tester)), staticPaints);
        expect(picture.recordings, 1);
      });

      testWidgets('ticks while someone is home, and not when nobody is', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(null),
            ),
          ),
        );
        await tester.pump();
        expect(_ticking(tester), isFalse);

        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(_ticking(tester), isTrue);

        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(null),
            ),
          ),
        );
        await tester.pump(AppMotion.presence);
        await tester.pump(const Duration(milliseconds: 16));
        expect(_ticking(tester), isFalse);
      });

      testWidgets('runs no ticker under reduce motion', (tester) async {
        await tester.pumpWidget(
          host(
            _reduced(
              Glasshouse(
                freeLabel: 'free',
                onAction: null,
                onSelect: null,
                view: _anaIn(0),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(_ticking(tester), isFalse);
        expect(_life(tester).reduced, isTrue);
      });

      testWidgets('runs no ticker under TickerMode off', (tester) async {
        await tester.pumpWidget(
          host(
            TickerMode(
              enabled: false,
              child: Glasshouse(
                freeLabel: 'free',
                onAction: null,
                onSelect: null,
                view: _anaIn(0),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(_ticking(tester), isFalse);

        await tester.pumpWidget(
          host(
            TickerMode(
              enabled: true,
              child: Glasshouse(
                freeLabel: 'free',
                onAction: null,
                onSelect: null,
                view: _anaIn(0),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(_ticking(tester), isTrue);
      });

      testWidgets('a member changing rooms leaves one and arrives in the '
          'other', (tester) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(1),
            ),
          ),
        );
        await tester.pump(AppMotion.presenceOrb ~/ 2);

        List<String> rooms(Iterable<GlasshouseLifeSprite> sprites) => [
          for (final sprite in sprites)
            if (sprite.dweller.key == 'member:ana') sprite.dweller.roomId,
        ];
        final midway = _sprites(tester);
        final leaving = midway.where((s) => s.sinceDeparture != null);
        final arriving = midway.where((s) => s.sinceArrival != null);
        expect(rooms(leaving), ['r0']);
        expect(rooms(arriving), ['r1']);
        for (final sprite in [...leaving, ...arriving]) {
          final presence = sprite.presence(
            AppMotion.presenceOrb,
            AppMotion.presenceOrbCurve,
          );
          expect(presence, inExclusiveRange(0, 1));
        }

        await tester.pump(AppMotion.presence);
        final settled = _sprites(tester);
        expect(rooms(settled), ['r1']);
        expect(settled.every((s) => s.sinceArrival == null), isTrue);
      });

      testWidgets('under reduce motion a move is a short fade, then the '
          'ticker stops', (tester) async {
        await tester.pumpWidget(
          host(
            _reduced(
              Glasshouse(
                freeLabel: 'free',
                onAction: null,
                onSelect: null,
                view: _anaIn(0),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(
          host(
            _reduced(
              Glasshouse(
                freeLabel: 'free',
                onAction: null,
                onSelect: null,
                view: _anaIn(1),
              ),
            ),
          ),
        );
        await tester.pump(AppMotion.presenceOrbReduced.duration ~/ 2);
        expect(_ticking(tester), isTrue);
        // Ana and the glow of her room leave r0 and arrive in r1.
        expect(_sprites(tester), hasLength(4));

        await tester.pump(AppMotion.presenceOrbReduced.duration);
        await tester.pump(const Duration(milliseconds: 16));
        expect(_ticking(tester), isFalse);
        expect([
          for (final sprite in _sprites(tester)) sprite.dweller.roomId,
        ], everyElement('r1'));
      });

      testWidgets('bakes its pictures once and draws them each frame', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        for (var frame = 0; frame < 5; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(_life(tester).atlas.bakes, 1);
      });

      testWidgets('disposes its atlas with the widget', (tester) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        final life = _life(tester);

        await tester.pumpWidget(host(const SizedBox()));

        expect(
          () => life.atlas.of(
            life.motion.dwellers,
            plan: life.plan,
            pixels: 1,
            palette: life.palette,
          ),
          throwsAssertionError,
        );
      });

      testWidgets('stops its ticker when it goes away', (tester) async {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: _anaIn(0),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.pumpWidget(host(const SizedBox()));
        await tester.pump();

        expect(tester.binding.transientCallbackCount, 0);
      });
    });
  });

  group('selection', () {
    /// The home of the artboard with room [selected] selected.
    GlasshouseView selectedIn(String? selected) =>
        GlasshouseView(rooms: _anaIn(null).rooms, selectedRoomId: selected);

    /// Where the centre of the floor of [roomId] is drawn on the screen.
    Offset centreOf(WidgetTester tester, String roomId) {
      final house = _house;
      final plan = GlasshousePlan.pack(_anaIn(null).rooms);
      final projection = GlasshouseScene.of(plan)
          .projectionFor(tester.getSize(house), margin: AppSizes.houseEdge);
      return tester.getTopLeft(house) +
          projection.project(plan.placementOf(roomId)!.floor.center);
    }

    testWidgets('a tap on each room selects it, through the inverse '
        'projection', (tester) async {
      final picked = <String?>[];
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: picked.add,
            view: selectedIn(null),
          ),
        ),
      );
      for (final room in _anaIn(null).rooms) {
        await tester.tapAt(centreOf(tester, room.id));
      }
      expect(picked, [for (final room in _anaIn(null).rooms) room.id]);
    });

    testWidgets('a tap on the selected room or off every room clears it', (
      tester,
    ) async {
      final picked = <String?>[];
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: picked.add,
            view: selectedIn('r3'),
          ),
        ),
      );
      await tester.tapAt(centreOf(tester, 'r3'));
      await tester.tapAt(tester.getBottomLeft(_house) + const Offset(1, -1));
      expect(picked, [null, null]);
    });

    testWidgets('a tap off every room with nothing selected reports nothing', (
      tester,
    ) async {
      final picked = <String?>[];
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: picked.add,
            view: selectedIn(null),
          ),
        ),
      );
      await tester.tapAt(tester.getBottomLeft(_house) + const Offset(1, -1));
      expect(picked, isEmpty);
    });

    testWidgets('is not tappable without onSelect', (tester) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: selectedIn(null),
          ),
        ),
      );
      expect(
        find.descendant(of: _house, matching: find.byType(GestureDetector)),
        findsNothing,
      );
    });

    testWidgets('outlines the selected room at once when it starts', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: selectedIn('r3'),
          ),
        ),
      );
      await tester.pump();
      final outline = _life(tester).outline;
      expect(outline.outlinesAt(_life(tester).clock.value), [('r3', 1.0)]);
      expect(_ticking(tester), isFalse);
    });

    testWidgets('fades the outline over motion.room-outline in the animated '
        'layer, then stops ticking', (tester) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: selectedIn(null),
          ),
        ),
      );
      final staticPaints = _boundary(tester).debugSymmetricPaintCount;

      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: selectedIn('r4'),
          ),
        ),
      );
      await tester.pump(AppMotion.roomOutline ~/ 2);
      final life = _life(tester);
      expect(_ticking(tester), isTrue);
      final (id, alpha) = life.outline.outlinesAt(life.clock.value).single;
      expect(id, 'r4');
      expect(alpha, inExclusiveRange(0, 1));

      await tester.pump(AppMotion.roomOutline);
      await tester.pump(const Duration(milliseconds: 16));
      expect(life.outline.outlinesAt(life.clock.value), [('r4', 1.0)]);
      expect(life.outline.settledAt(life.clock.value), isTrue);
      // The callout's spring settles after the outline.
      await tester.pumpAndSettle();
      expect(_ticking(tester), isFalse);
      expect(_boundary(tester).debugSymmetricPaintCount, staticPaints);
    });

    testWidgets('under reduce motion the outline is a 150 ms fade', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _reduced(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: selectedIn(null),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        host(
          _reduced(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: selectedIn('r4'),
            ),
          ),
        ),
      );
      final outline = _life(tester).outline;
      expect(outline.length, AppMotion.roomOutlineReduced.duration);
      expect(outline.curve, Curves.linear);

      await tester.pump(AppMotion.roomOutlineReduced.duration);
      await tester.pump(const Duration(milliseconds: 16));
      final life = _life(tester);
      expect(life.outline.outlinesAt(life.clock.value), [('r4', 1.0)]);
      expect(life.outline.settledAt(life.clock.value), isTrue);
    });

    testWidgets('a selected room that leaves the home loses its outline', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: selectedIn('r3'),
          ),
        ),
      );
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: GlasshouseView(
              rooms: _anaIn(null).rooms.take(3).toList(),
              selectedRoomId: 'r3',
            ),
          ),
        ),
      );
      await tester.pump(AppMotion.roomOutline);
      await tester.pump(const Duration(milliseconds: 16));
      final life = _life(tester);
      expect(life.outline.outlinesAt(life.clock.value), isEmpty);
    });
  });

  group('room chips', () {
    /// The home of the artboard: Ana in the first bedroom, the rest free.
    GlasshouseView home({String? selected}) => GlasshouseView(
      rooms: [
        for (final (index, kind) in _kinds.indexed)
          GlasshouseRoom(
            room: RoomView(id: 'r$index', name: 'Room $index'),
            kind: kind,
            semanticLabel: index == 0
                ? 'Room $index, Ana is here'
                : 'Room $index, free',
            glow: index == 0,
            occupants: [if (index == 0) _ana()],
          ),
      ],
      selectedRoomId: selected,
    );

    List<RoomChip> chips(WidgetTester tester) =>
        tester.widgetList<RoomChip>(find.byType(RoomChip)).toList();

    testWidgets('one chip per room, in creation order, named by its label', (
      tester,
    ) async {
      _tall(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: home(),
          ),
        ),
      );

      expect(
        [for (final chip in chips(tester)) chip.room.id],
        [for (final room in home().rooms) room.id],
      );
      expect(chips(tester).first.occupant, _ana());
      for (final room in home().rooms) {
        expect(find.byKey(Key('room.chip.${room.id}')), findsOneWidget);
        expect(find.bySemanticsLabel(room.semanticLabel), findsOneWidget);
      }
      expect(find.text('free'), findsNWidgets(_kinds.length - 1));
      handle.dispose();
    });

    testWidgets('a taken room with nobody in it says so on its chip and '
        'draws no orb', (tester) async {
      _tall(tester);
      final rooms = home().rooms;
      final view = GlasshouseView(
        rooms: [
          rooms[0],
          GlasshouseRoom(
            room: rooms[1].room,
            kind: rooms[1].kind,
            semanticLabel: 'Room 1, in use by Ana',
            takenLabel: 'In use',
          ),
          rooms[2],
        ],
      );
      for (final collapsed in [false, true]) {
        await tester.pumpWidget(
          host(
            Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: null,
              view: view,
              collapsed: collapsed,
            ),
          ),
        );

        expect(
          [for (final chip in chips(tester)) chip.takenLabel],
          [null, 'In use', null],
        );
        expect(find.text('In use'), findsOneWidget);
        expect(find.text('free'), findsOneWidget);
        // Ana's orb on her chip, and in the collapsed row of orbs.
        expect(find.byType(AppPebble), findsNWidgets(collapsed ? 2 : 1));
        if (!collapsed) {
          expect(
            [
              for (final sprite in _sprites(tester))
                if (sprite.dweller.key.startsWith('member:'))
                  sprite.dweller.key,
            ],
            ['member:ana'],
          );
        }
      }
    });

    testWidgets('a tap on a chip selects its room, and on the selected one '
        'clears it', (tester) async {
      _tall(tester);
      final picked = <String?>[];
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: picked.add,
            view: home(selected: 'r1'),
          ),
        ),
      );
      expect(
        [for (final chip in chips(tester)) chip.selected],
        [false, true, false, false, false, false],
      );

      await tester.tap(find.byKey(const Key('room.chip.r4')));
      await tester.tap(find.byKey(const Key('room.chip.r1')));
      expect(picked, ['r4', null]);
    });

    testWidgets('chips are disabled without onSelect', (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: home(),
          ),
        ),
      );
      expect(chips(tester).every((chip) => chip.onTap == null), isTrue);
    });

    testWidgets('chips and house stay in sync', (tester) async {
      _tall(tester);
      String? selected;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => Glasshouse(
              freeLabel: 'free',
              onAction: null,
              onSelect: (id) => setState(() => selected = id),
              view: home(selected: selected),
            ),
          ),
        ),
      );
      final plan = GlasshousePlan.pack(home().rooms);
      final projection = GlasshouseScene.of(plan)
          .projectionFor(tester.getSize(_house), margin: AppSizes.houseEdge);

      await tester.tapAt(
        tester.getTopLeft(_house) +
            projection.project(plan.placementOf('r5')!.floor.center),
      );
      await tester.pump();
      expect(chips(tester).singleWhere((chip) => chip.selected).room.id, 'r5');

      await tester.tap(find.byKey(const Key('room.chip.r2')));
      await tester.pump();
      await tester.pump(AppMotion.roomOutline);
      final life = _life(tester);
      expect(life.outline.selected, 'r2');
      expect(life.outline.outlinesAt(life.clock.value), [('r2', 1.0)]);
    });
  });

  group('collapsed layout', () {
    final collapsedLayout = find.byKey(const Key('glasshouse.collapsed'));

    /// A home of [count] rooms of every kind in turn, Ana in the first.
    GlasshouseView rooms(int count) => GlasshouseView(
      rooms: [
        for (var index = 0; index < count; index++)
          GlasshouseRoom(
            room: RoomView(id: 'r$index', name: 'r$index'),
            kind: GlasshouseRoomKind
                .values[index % GlasshouseRoomKind.values.length],
            semanticLabel: 'r$index',
            occupants: [if (index == 0) _ana()],
          ),
      ],
    );

    Future<void> pump(
      WidgetTester tester, {
      int count = 6,
      double textScale = 1,
      bool collapsed = false,
    }) => tester.pumpWidget(
      host(
        Glasshouse(
          freeLabel: 'free',
          onAction: null,
          onSelect: null,
          view: rooms(count),
          collapsed: collapsed,
        ),
        textScale: textScale,
      ),
    );

    void expectCollapsed({required bool collapsed}) {
      expect(collapsedLayout, collapsed ? findsOneWidget : findsNothing);
      expect(_house, collapsed ? findsNothing : findsOneWidget);
      expect(find.byType(RoomChip), findsWidgets);
    }

    testWidgets('shows the house up to 12 rooms and collapses above', (
      tester,
    ) async {
      _tall(tester);
      await pump(tester, count: GlasshousePlan.maxDrawnRooms);
      expectCollapsed(collapsed: false);
      await pump(tester, count: GlasshousePlan.maxDrawnRooms + 1);
      expectCollapsed(collapsed: true);
      expect(find.byType(RoomChip), findsNWidgets(13));
    });

    testWidgets('collapses from a text scale of 1.5', (tester) async {
      _tall(tester);
      await pump(tester, textScale: 1.49);
      expectCollapsed(collapsed: false);
      await pump(tester, textScale: Glasshouse.collapseTextScale);
      expectCollapsed(collapsed: true);
      await pump(tester, textScale: 1.51);
      expectCollapsed(collapsed: true);
    });

    testWidgets('collapses on a screen less than 600 tall', (tester) async {
      addTearDown(tester.view.reset);
      final ratio = tester.view.devicePixelRatio;
      tester.view.physicalSize =
          const Size(800, Glasshouse.collapseHeight) * ratio;
      await pump(tester);
      expectCollapsed(collapsed: false);
      tester.view.physicalSize =
          const Size(800, Glasshouse.collapseHeight - 1) * ratio;
      await pump(tester);
      expectCollapsed(collapsed: true);
    });

    testWidgets('collapses when asked to', (tester) async {
      _tall(tester);
      await pump(tester, collapsed: true);
      expectCollapsed(collapsed: true);
    });

    testWidgets('shows the orbs of everyone in, out of semantics, and runs '
        'no ticker', (tester) async {
      _tall(tester);
      await pump(tester, collapsed: true);
      await tester.pump();
      final orbs = find.byKey(const Key('glasshouse.orbs'));
      final pebbles = tester.widgetList<AppPebble>(
        find.descendant(of: orbs, matching: find.byType(AppPebble)),
      );
      expect([for (final pebble in pebbles) pebble.initials], ['A']);
      expect(
        find.ancestor(of: orbs, matching: find.byType(ExcludeSemantics)),
        findsOneWidget,
      );
      expect(_ticking(tester), isFalse);
    });

    testWidgets('shows no orbs when nobody is in', (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        host(
          Glasshouse(
            freeLabel: 'free',
            onAction: null,
            onSelect: null,
            view: _anaIn(null),
            collapsed: true,
          ),
        ),
      );
      expect(find.byKey(const Key('glasshouse.orbs')), findsNothing);
      expect(find.byType(RoomChip), findsNWidgets(_kinds.length));
    });
  });

  group('callout', () {
    final callout = find.byKey(const Key('glasshouse.callout'));
    final action = find.byKey(const Key('glasshouse.callout.action'));

    /// The home of the artboard: Ana in the first bedroom with no action,
    /// every other room free with the action "Use".
    GlasshouseView home({String? selected}) => GlasshouseView(
      rooms: [
        for (final (index, kind) in _kinds.indexed)
          GlasshouseRoom(
            room: RoomView(id: 'r$index', name: 'Room $index'),
            kind: kind,
            semanticLabel: 'Room $index',
            occupants: [if (index == 0) _ana()],
            status: index == 0 ? 'Ana · 12 min' : 'Free',
            actionLabel: index == 0 ? null : 'Use',
          ),
      ],
      selectedRoomId: selected,
    );

    Widget glasshouse(
      GlasshouseView view, {
      ValueChanged<String>? onAction,
      bool collapsed = false,
    }) => Glasshouse(
      freeLabel: 'free',
      onSelect: (_) {},
      onAction: onAction,
      view: view,
      collapsed: collapsed,
    );

    /// The scale the callout is drawn at.
    double scaleOf(WidgetTester tester) => tester
        .widget<Transform>(
          find.ancestor(of: callout, matching: find.byType(Transform)).first,
        )
        .transform
        .entry(0, 0);

    double opacityOf(WidgetTester tester) => tester
        .widget<Opacity>(
          find.ancestor(of: callout, matching: find.byType(Opacity)).first,
        )
        .opacity;

    testWidgets('shows nothing while no room is selected', (tester) async {
      _tall(tester);
      await tester.pumpWidget(host(glasshouse(home())));
      expect(callout, findsNothing);
    });

    testWidgets('shows the name, the status and the action of the selected '
        'room, and reports the action', (tester) async {
      _tall(tester);
      final handle = tester.ensureSemantics();
      final acted = <String>[];
      await tester.pumpWidget(
        host(glasshouse(home(selected: 'r4'), onAction: acted.add)),
      );

      expect(
        find.descendant(of: callout, matching: find.text('Room 4')),
        findsOneWidget,
      );
      expect(find.text('Free'), findsOneWidget);
      expect(
        find.descendant(of: callout, matching: find.byType(AppGlass)),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Free')), findsOneWidget);
      await tester.tap(action);
      expect(acted, ['r4']);
      handle.dispose();
    });

    testWidgets('a null onAction disables the action', (tester) async {
      _tall(tester);
      await tester.pumpWidget(host(glasshouse(home(selected: 'r4'))));
      expect(tester.widget<AppButton>(action).onPressed, isNull);
    });

    testWidgets('a room with no action shows the orb of its first occupant', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(host(glasshouse(home(selected: 'r0'))));
      expect(action, findsNothing);
      expect(find.text('Ana · 12 min'), findsOneWidget);
      final orb = tester.widget<AppPebble>(
        find.descendant(of: callout, matching: find.byType(AppPebble)),
      );
      expect(orb.initials, 'A');
    });

    testWidgets('stands in the corner of the house nearest its room', (
      tester,
    ) async {
      _tall(tester);
      final plan = GlasshousePlan.pack(home().rooms);
      final corners = <String>{};
      for (final room in home().rooms) {
        await tester.pumpWidget(host(glasshouse(home(selected: room.id))));
        await _settle(tester);
        final house = tester.getRect(_house);
        final projection = GlasshouseScene.of(plan)
            .projectionFor(house.size, margin: AppSizes.houseEdge);
        final centre =
            house.topLeft +
            projection.project(plan.placementOf(room.id)!.floor.center);
        final box = tester.getRect(callout);
        final left = centre.dx < house.center.dx;
        final top = centre.dy < house.center.dy;
        expect(
          left ? box.left : box.right,
          moreOrLessEquals(left ? house.left : house.right),
          reason: room.id,
        );
        expect(
          top ? box.top : box.bottom,
          moreOrLessEquals(top ? house.top : house.bottom),
          reason: room.id,
        );
        corners.add('$left $top');
      }
      // The home of the artboard puts callouts in more than one corner.
      expect(corners.length, greaterThan(1));
    });

    testWidgets('pops from 0.86 on spring.pop, and plays it back when the '
        'selection is cleared', (tester) async {
      _tall(tester);
      await tester.pumpWidget(host(glasshouse(home())));
      await tester.pumpWidget(host(glasshouse(home(selected: 'r4'))));
      expect(scaleOf(tester), moreOrLessEquals(AppMotion.popFromScale));
      expect(opacityOf(tester), 0);

      await tester.pump(const Duration(milliseconds: 60));
      expect(scaleOf(tester), inExclusiveRange(AppMotion.popFromScale, 1.2));
      await _settle(tester);
      expect(scaleOf(tester), moreOrLessEquals(1));
      expect(opacityOf(tester), 1);

      await tester.pumpWidget(host(glasshouse(home())));
      await tester.pump(const Duration(milliseconds: 60));
      expect(callout, findsOneWidget);
      expect(
        tester.widget<AppButton>(action).onPressed,
        isNull,
        reason: 'not while it goes',
      );
      await _settle(tester);
      expect(callout, findsNothing);
    });

    testWidgets('outlines and shows the room selected at the start at once', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(host(glasshouse(home(selected: 'r4'))));
      expect(scaleOf(tester), 1);
      expect(opacityOf(tester), 1);
    });

    testWidgets('under reduce motion it fades over 150 ms with no scale', (
      tester,
    ) async {
      _tall(tester);
      await tester.pumpWidget(host(_reduced(glasshouse(home()))));
      await tester.pumpWidget(host(_reduced(glasshouse(home(selected: 'r4')))));
      await tester.pump(AppMotion.popSpring.reduced.duration ~/ 2);
      expect(scaleOf(tester), 1);
      expect(opacityOf(tester), closeTo(0.5, 0.15));
      await tester.pump(AppMotion.popSpring.reduced.duration);
      expect(opacityOf(tester), 1);
    });

    testWidgets('is Clay under reduce transparency', (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        host(
          AppAccessibilityScope(
            reduceTransparency: true,
            child: glasshouse(home(selected: 'r4')),
          ),
        ),
      );
      expect(
        find.descendant(of: callout, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
      await tester.pumpWidget(host(glasshouse(home(selected: 'r4'))));
      expect(
        find.descendant(of: callout, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
    });

    testWidgets('sits under the chips in the collapsed layout', (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        host(glasshouse(home(selected: 'r4'), collapsed: true)),
      );
      expect(callout, findsOneWidget);
      final lastChip = tester.getRect(find.byType(RoomChip).last);
      expect(
        tester.getRect(callout).top,
        greaterThanOrEqualTo(lastChip.bottom + AppSpacing.md),
      );
    });
  });
}
