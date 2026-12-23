import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Expects the box of every widget [content] finds to sit inside the rounded
/// outline of the room tile [tile] finds, within its border: the four corners
/// of the box clear the arcs, not only the straight edges.
void expectClearOfTileOutline(
  WidgetTester tester, {
  required Finder tile,
  required Finder content,
  String? reason,
}) {
  final outline = RRect.fromRectAndRadius(
    tester.getRect(tile),
    const Radius.circular(AppRadius.tile),
  ).deflate(AppSizes.borderRoom);
  final count = content.evaluate().length;
  expect(count, isPositive, reason: reason);
  for (var i = 0; i < count; i++) {
    final box = tester.getRect(content.at(i));
    for (final corner in [
      box.topLeft,
      box.topRight,
      box.bottomLeft,
      box.bottomRight,
    ]) {
      expect(
        outline.contains(corner),
        isTrue,
        reason: '$reason: $box crosses the outline of ${outline.outerRect}',
      );
    }
  }
}
