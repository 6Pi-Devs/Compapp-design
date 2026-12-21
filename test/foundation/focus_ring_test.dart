import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/focus_ring.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';
import '../helpers/painted_pixels.dart';

const Key _child = Key('child');
const Key _ring = Key('ring');
final Finder _ringFinder = find.byKey(_ring);

Widget _target(FocusNode node, {FocusNode? inner}) => Padding(
  padding: const EdgeInsets.all(AppSpacing.md),
  child: Align(
    alignment: AlignmentDirectional.topStart,
    child: Focus(
      focusNode: node,
      child: FocusRing(
        node: node,
        radius: const Radius.circular(AppRadius.tile),
        ringKey: _ring,
        child: SizedBox(
          key: _child,
          width: 120,
          height: 48,
          child: inner == null
              ? null
              : Focus(focusNode: inner, child: const SizedBox.expand()),
        ),
      ),
    ),
  ),
);

void _highlight(WidgetTester tester, FocusHighlightStrategy strategy) {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy = strategy;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

/// The pixels that differ between [a] and [b], split by whether they lie
/// inside [area] (in the coordinates of the host boundary).
({int inside, int outside}) _diff(
  List<Color> a,
  List<Color> b,
  Rect area,
  int width,
) {
  var inside = 0;
  var outside = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] == b[i]) continue;
    final point = Offset((i % width) + 0.5, (i ~/ width) + 0.5);
    if (area.contains(point)) {
      inside++;
    } else {
      outside++;
    }
  }
  return (inside: inside, outside: outside);
}

void main() {
  late FocusNode node;
  setUp(() => node = FocusNode());
  tearDown(() => node.dispose());

  testWidgets('a touch focus shows no ring', (tester) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTouch);
    await tester.pumpWidget(host(_target(node)));
    final before = await paintedPixels(tester, hostBoundaryKey);

    node.requestFocus();
    await tester.pumpAndSettle();

    expect(node.hasPrimaryFocus, isTrue);
    expect(_ringFinder, findsNothing);
    expect(await paintedPixels(tester, hostBoundaryKey), before);
  });

  testWidgets('a keyboard focus shows 2 px of ink outside the child', (
    tester,
  ) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTraditional);
    await tester.pumpWidget(host(_target(node)));
    final before = await paintedPixels(tester, hostBoundaryKey);

    node.requestFocus();
    await tester.pumpAndSettle();

    expect(_ringFinder, findsOneWidget);
    final origin = tester.getTopLeft(find.byKey(hostBoundaryKey));
    final child = tester.getRect(find.byKey(_child)).shift(-origin);
    final width = tester.getSize(find.byKey(hostBoundaryKey)).width.round();
    final after = await paintedPixels(tester, hostBoundaryKey);

    final ring = _diff(
      before,
      after,
      child.inflate(AppSizes.borderEmphasis),
      width,
    );
    expect(ring.inside, greaterThan(100), reason: 'the ring is drawn');
    expect(ring.outside, 0, reason: 'it stays within 2 px of the child');
    const corner = AppRadius.tile;
    for (final inside in [
      Rect.fromLTRB(
        child.left,
        child.top + corner,
        child.right,
        child.bottom - corner,
      ),
      Rect.fromLTRB(
        child.left + corner,
        child.top,
        child.right - corner,
        child.bottom,
      ),
    ]) {
      expect(
        _diff(before, after, inside, width).inside,
        0,
        reason: 'it is drawn outside the straight edges of the child',
      );
    }
    final edge = await paintedPixels(
      tester,
      hostBoundaryKey,
      region: Rect.fromLTWH(
        child.left + AppRadius.tile,
        child.top - AppSizes.borderEmphasis,
        child.width - AppRadius.tile * 2,
        AppSizes.borderEmphasis,
      ),
    );
    expect(
      countPixels(edge, CompappTheme.light.colorScheme.onSurface),
      edge.length,
      reason: 'in the ink color',
    );
  });

  testWidgets('follows the highlight mode while focused', (tester) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTouch);
    await tester.pumpWidget(host(_target(node)));
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(_ringFinder, findsNothing);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pumpAndSettle();
    expect(_ringFinder, findsOneWidget);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.pumpAndSettle();
    expect(_ringFinder, findsNothing);
  });

  testWidgets('goes away with the focus', (tester) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTraditional);
    await tester.pumpWidget(host(_target(node)));
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(_ringFinder, findsOneWidget);

    node.unfocus();
    await tester.pumpAndSettle();

    expect(_ringFinder, findsNothing);
  });

  testWidgets('a descendant holding the primary focus shows no ring', (
    tester,
  ) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTraditional);
    final inner = FocusNode();
    addTearDown(inner.dispose);
    await tester.pumpWidget(host(_target(node, inner: inner)));

    inner.requestFocus();
    await tester.pumpAndSettle();

    expect(node.hasFocus, isTrue);
    expect(_ringFinder, findsNothing);
  });

  testWidgets('follows a new node and no longer the old one', (tester) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTraditional);
    final other = FocusNode();
    addTearDown(other.dispose);
    await tester.pumpWidget(host(_target(node)));
    await tester.pumpWidget(host(_target(other)));
    expect(_ringFinder, findsNothing);

    other.requestFocus();
    await tester.pumpAndSettle();
    expect(_ringFinder, findsOneWidget);

    other.unfocus();
    await tester.pumpAndSettle();
    expect(_ringFinder, findsNothing);

    final detached = Focus(focusNode: node, child: const SizedBox());
    await tester.pumpWidget(host(Column(children: [detached, _target(other)])));
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    expect(_ringFinder, findsNothing, reason: 'the old node is not followed');
  });

  testWidgets('lays the child out as it would be on its own', (tester) async {
    _highlight(tester, FocusHighlightStrategy.alwaysTraditional);
    await tester.pumpWidget(
      host(
        const Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(key: _child, width: 120, height: 48),
        ),
      ),
    );
    final bare = tester.getRect(find.byKey(_child));

    await tester.pumpWidget(
      host(
        Align(
          alignment: AlignmentDirectional.topStart,
          child: Focus(
            focusNode: node,
            child: FocusRing(
              node: node,
              radius: Radius.zero,
              child: const SizedBox(key: _child, width: 120, height: 48),
            ),
          ),
        ),
      ),
    );
    node.requestFocus();
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byKey(_child)), bare);
    expect(tester.getSize(find.byType(FocusRing)), bare.size);
  });
}
