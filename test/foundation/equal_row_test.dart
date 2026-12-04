import 'package:compapp_design/src/foundation/equal_row.dart';
import 'package:compapp_design/src/foundation/focus_last.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _cell(int i, {double height = 20}) =>
    SizedBox(key: Key('cell.$i'), height: height + i);

Widget _row({
  double? width = 300,
  TextDirection direction = TextDirection.ltr,
  List<Widget>? children,
}) => Directionality(
  textDirection: direction,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: EqualRow(
        key: const Key('row'),
        textDirection: direction,
        children: children ?? [for (var i = 0; i < 3; i++) _cell(i)],
      ),
    ),
  ),
);

Rect _rect(WidgetTester tester, int i) =>
    tester.getRect(find.byKey(Key('cell.$i')));

void main() {
  testWidgets('shares the width in equal columns, as tall as the tallest', (
    tester,
  ) async {
    await tester.pumpWidget(_row());

    expect(tester.getSize(find.byKey(const Key('row'))), const Size(300, 22));
    for (var i = 0; i < 3; i++) {
      expect(_rect(tester, i), Rect.fromLTWH(100.0 * i, 0, 100, 20.0 + i));
    }
  });

  testWidgets('mirrors in right to left', (tester) async {
    await tester.pumpWidget(_row(direction: TextDirection.rtl));

    expect(_rect(tester, 0).left, 200);
    expect(_rect(tester, 2).left, 0);
  });

  testWidgets('measures intrinsic sizes as a row of equal columns', (
    tester,
  ) async {
    await tester.pumpWidget(
      _row(
        children: [
          const SizedBox(width: 30, height: 10),
          const SizedBox(width: 50, height: 40),
        ],
      ),
    );
    final row = tester.renderObject<RenderBox>(find.byKey(const Key('row')));

    expect(row.getMinIntrinsicWidth(double.infinity), 100);
    expect(row.getMaxIntrinsicWidth(double.infinity), 100);
    expect(row.getMinIntrinsicHeight(300), 40);
    expect(row.getMaxIntrinsicHeight(300), 40);
    expect(row.getDryLayout(const BoxConstraints(maxWidth: 300)).height, 40);
  });

  testWidgets('lays out at its widest intrinsic column without a width', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: IntrinsicWidth(
            child: EqualRow(
              key: Key('row'),
              textDirection: TextDirection.ltr,
              children: [
                SizedBox(width: 30, height: 10),
                SizedBox(width: 50, height: 10),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('row'))).width, 100);
  });

  testWidgets('paints the child with focus after the others', (tester) async {
    final nodes = [for (var i = 0; i < 3; i++) FocusNode()];
    addTearDown(() {
      for (final node in nodes) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      _row(
        children: [
          for (var i = 0; i < 3; i++)
            FocusLast(
              key: ValueKey(i),
              child: Focus(focusNode: nodes[i], child: _cell(i)),
            ),
        ],
      ),
    );
    final row = tester.renderObject<RenderEqualRow>(
      find.byKey(const Key('row')),
    );
    List<bool> flags() {
      final result = <bool>[];
      row.visitChildren((child) {
        result.add((child.parentData! as FocusLastParentData).paintLast);
      });
      return result;
    }

    expect(flags(), [false, false, false]);

    nodes[1].requestFocus();
    await tester.pump();
    await tester.pump();
    expect(flags(), [false, true, false]);

    final painted = <Offset>[];
    final context = _RecordingContext(painted);
    row.paint(context, Offset.zero);
    expect(painted, [Offset.zero, const Offset(200, 0), const Offset(100, 0)]);

    nodes[1].unfocus();
    await tester.pump();
    await tester.pump();
    expect(flags(), [false, false, false]);
  });
}

/// Records where each child is painted, in order.
class _RecordingContext extends Fake implements PaintingContext {
  new(this.painted);

  final List<Offset> painted;

  @override
  void paintChild(RenderObject child, Offset offset) => painted.add(offset);
}
