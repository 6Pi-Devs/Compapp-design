import 'package:compapp_design/src/foundation/height_factor.dart';
import 'package:compapp_design/src/foundation/render_height_factor.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/transitions.dart';

void main() {
  Widget factor(double value) => transitionHost(
    HeightFactor(
      factor: AlwaysStoppedAnimation(value),
      child: const ProbeBox('a'),
    ),
  );

  for (final value in [0.0, 0.5, 1.0]) {
    testWidgets('takes $value of the height of its child', (tester) async {
      await tester.pumpWidget(factor(value));

      final box = tester.renderObject<RenderHeightFactor>(
        find.byType(HeightFactor),
      );
      expect(box.size, Size(200, 100 * value));
      expect(tester.getSize(probe('a')), const Size(200, 100));
      expect(probeTop(tester, 'a'), 0);
      expect(box.getMinIntrinsicHeight(200), 100 * value);
      expect(box.getMaxIntrinsicHeight(200), 100 * value);
      expect(box.getMaxIntrinsicWidth(100), 200);
      expect(box.getDryLayout(const BoxConstraints()), box.size);
      expect(box, value < 1 ? (paints..clipRect()) : isNot(paints..clipRect()));
    });
  }

  testWidgets('follows its animation and stops listening when it goes', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, value: 0.2);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      transitionHost(
        HeightFactor(factor: controller, child: const ProbeBox('a')),
      ),
    );
    expect(tester.getSize(find.byType(HeightFactor)).height, 20);

    controller.value = 0.8;
    await tester.pump();
    expect(tester.getSize(find.byType(HeightFactor)).height, 80);

    await tester.pumpWidget(factor(1));
    controller.value = 0.3;
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.getSize(find.byType(HeightFactor)).height, 100);
  });
}
