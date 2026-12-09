import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/painted_color.dart';

const _boundary = Key('boundary');
const _ground = Color(0xFF000000);

Widget _host(
  Widget child, {
  bool disableAnimations = false,
  bool tickers = true,
}) {
  return MaterialApp(
    theme: CompappTheme.light,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickers,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: _boundary,
            child: ColoredBox(
              color: _ground,
              child: SizedBox(width: 300, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AppSkeleton', () {
    testWidgets('takes its size, or the width of its parent', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton(key: Key('sized'), height: 26, width: 190),
              AppSkeleton(key: Key('fill'), height: 60),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const Key('sized'))),
        const Size(190, 26),
      );
      expect(
        tester.getSize(find.byKey(const Key('fill'))),
        const Size(300, 60),
      );
    });

    test('each shape takes its radius from the tokens', () {
      expect(AppSkeletonShape.pill.radius, AppRadius.pill);
      expect(AppSkeletonShape.row.radius, AppRadius.row);
      expect(AppSkeletonShape.tile.radius, AppRadius.tile);
    });

    testWidgets('is excluded from semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(const AppSkeleton(height: 40)));

      expect(
        find.descendant(
          of: find.byType(AppSkeleton),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      expect(tester.getSemantics(find.byType(AppSkeleton)).label, isEmpty);
      semantics.dispose();
    });

    testWidgets('shimmers in a loop of motion.shimmer', (tester) async {
      await tester.pumpWidget(_host(const AppSkeleton(height: 40)));

      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(AppMotion.shimmer * 3);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('stays at a fixed fill with no ticker under reduce motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const AppSkeleton(
            height: 40,
            width: 200,
            shape: AppSkeletonShape.row,
          ),
          disableAnimations: true,
        ),
      );

      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.transientCallbackCount, 0);
      final clay = CompappTheme.light.colorScheme.surface;
      final expected = Color.alphaBlend(
        clay.withValues(alpha: AppDecor.skeleton),
        _ground,
      );
      final painted = await paintedColorAt(
        tester,
        _boundary,
        const Offset(100, 20),
      );
      expect(painted.r, closeTo(expected.r, 0.02));
      expect(painted.g, closeTo(expected.g, 0.02));
      expect(painted.b, closeTo(expected.b, 0.02));
    });

    testWidgets('does not tick with tickers off', (tester) async {
      await tester.pumpWidget(
        _host(const AppSkeleton(height: 40), tickers: false),
      );
      await tester.pump(AppMotion.shimmer);

      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('stops when reduce motion turns on', (tester) async {
      await tester.pumpWidget(_host(const AppSkeleton(height: 40)));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(
        _host(const AppSkeleton(height: 40), disableAnimations: true),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
