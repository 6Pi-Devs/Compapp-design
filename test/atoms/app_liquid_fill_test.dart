import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/liquid_fill_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _color = Color(0xFF3A1DB4);
const _size = Size(160, 128);

Widget _host(
  Widget child, {
  bool disableAnimations = false,
  bool tickers = true,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickers,
        child: Center(
          child: SizedBox.fromSize(size: _size, child: child),
        ),
      ),
    ),
  );
}

AppLiquidFill _liquid({
  double level = 0.5,
  bool running = true,
  int staggerIndex = 0,
}) => AppLiquidFill(
  level: level,
  color: _color,
  running: running,
  staggerIndex: staggerIndex,
);

LiquidFillPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(AppLiquidFill),
      matching: find.byType(CustomPaint),
    ),
  );
  return paint.painter! as LiquidFillPainter;
}

double _level(WidgetTester tester) => _painter(tester).level.value;
double _phase(WidgetTester tester) => _painter(tester).phase.value;

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(AppLiquidFill),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  group('AppLiquidFill', () {
    testWidgets('rises from empty to its level in 700 ms, ease-out cubic', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_liquid()));
      expect(_level(tester), 0);

      await tester.pump(AppMotion.liquidRise ~/ 2);
      expect(
        _level(tester),
        closeTo(0.5 * AppMotion.liquidRiseCurve.transform(0.5), 0.01),
      );

      await tester.pump(AppMotion.liquidRise ~/ 2);
      expect(_level(tester), 0.5);
    });

    testWidgets('idles as a wave that loops over 6 s, 7 s when odd', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_liquid()));
      await tester.pump(const Duration(seconds: 3));
      expect(_phase(tester), closeTo(0.5, 0.01));
      expect(_painter(tester).amplitude, AppSizes.liquidWaveAmplitude);

      await tester.pumpWidget(
        _host(KeyedSubtree(key: UniqueKey(), child: _liquid(staggerIndex: 1))),
      );
      await tester.pump(const Duration(milliseconds: 3500));
      expect(
        _phase(tester),
        closeTo(3500 / AppMotion.liquidWaveMax.inMilliseconds, 0.01),
      );
    });

    testWidgets('glides to a new level the way it rises', (tester) async {
      await tester.pumpWidget(_host(_liquid()));
      await tester.pump(AppMotion.liquidRise);

      await tester.pumpWidget(_host(_liquid(level: 0.25)));
      await tester.pump(AppMotion.liquidRise ~/ 2);
      expect(_level(tester), greaterThan(0.25));
      expect(_level(tester), lessThan(0.5));

      await tester.pump(AppMotion.liquidRise ~/ 2);
      expect(_level(tester), 0.25);
    });

    testWidgets('clamps the level to the box', (tester) async {
      await tester.pumpWidget(_host(_liquid(level: 2)));
      await tester.pump(AppMotion.liquidRise);
      expect(_level(tester), 1);
    });

    testWidgets('drains in 500 ms, ease-in cubic, then stops ticking', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_liquid()));
      await tester.pump(AppMotion.liquidRise);

      await tester.pumpWidget(_host(_liquid(running: false)));
      await tester.pump(AppMotion.liquidDrain ~/ 2);
      expect(
        _level(tester),
        closeTo(0.5 * (1 - AppMotion.liquidDrainCurve.transform(0.5)), 0.01),
      );

      await tester.pump(AppMotion.liquidDrain ~/ 2);
      expect(_level(tester), 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('rises again when it runs again', (tester) async {
      await tester.pumpWidget(_host(_liquid(running: false)));
      expect(_level(tester), 0);
      expect(tester.binding.transientCallbackCount, 0);

      await tester.pumpWidget(_host(_liquid()));
      await tester.pump(AppMotion.liquidRise);
      expect(_level(tester), 0.5);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('does not tick when it is empty', (tester) async {
      await tester.pumpWidget(_host(_liquid(level: 0)));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
    });

    group('reduce motion', () {
      testWidgets('sets the level at once with a flat surface and no ticker', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_liquid(), disableAnimations: true));

        expect(_level(tester), 0.5);
        expect(_painter(tester).amplitude, 0);
        expect(_phase(tester), 0);
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.pumpWidget(
          _host(_liquid(level: 0.25), disableAnimations: true),
        );
        expect(_level(tester), 0.25);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('follows the app setting through AppAccessibilityScope', (
        tester,
      ) async {
        await tester.pumpWidget(
          AppAccessibilityScope(reduceMotion: true, child: _host(_liquid())),
        );

        expect(_level(tester), 0.5);
        expect(_painter(tester).amplitude, 0);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('fades out in 150 ms instead of draining', (tester) async {
        await tester.pumpWidget(_host(_liquid(), disableAnimations: true));

        await tester.pumpWidget(
          _host(_liquid(running: false), disableAnimations: true),
        );
        await tester.pump(AppMotion.liquidDrainReduced.duration ~/ 2);
        expect(_level(tester), 0.5);
        expect(_opacity(tester), closeTo(0.5, 0.01));

        await tester.pump(AppMotion.liquidDrainReduced.duration ~/ 2);
        expect(_opacity(tester), 0);
        await tester.pump(const Duration(milliseconds: 1));
        expect(_level(tester), 0);
        expect(_opacity(tester), 1);
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('settles a running rise when the setting turns on', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_liquid()));
        await tester.pump(AppMotion.liquidRise ~/ 4);
        expect(_level(tester), lessThan(0.5));

        await tester.pumpWidget(_host(_liquid(), disableAnimations: true));
        expect(_level(tester), 0.5);
        expect(_painter(tester).amplitude, 0);
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
      });
    });

    group('tickers off', () {
      testWidgets('shows the level without rising and runs no ticker', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_liquid(), tickers: false));
        await tester.pump(const Duration(seconds: 1));

        expect(_level(tester), 0.5);
        expect(_phase(tester), 0);
        expect(_painter(tester).amplitude, AppSizes.liquidWaveAmplitude);
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
      });

      testWidgets('pauses the wave off screen and resumes it on screen', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_liquid()));
        await tester.pump(const Duration(seconds: 1));
        final phase = _phase(tester);

        await tester.pumpWidget(_host(_liquid(), tickers: false));
        await tester.pump(const Duration(seconds: 2));
        expect(_phase(tester), phase);
        expect(tester.binding.transientCallbackCount, 0);

        await tester.pumpWidget(_host(_liquid()));
        await tester.pump(const Duration(seconds: 1));
        expect(_phase(tester), greaterThan(phase));
      });
    });

    testWidgets('repaints only its own layer', (tester) async {
      await tester.pumpWidget(_host(_liquid()));

      expect(
        find.descendant(
          of: find.byType(AppLiquidFill),
          matching: find.byType(RepaintBoundary),
        ),
        findsOneWidget,
      );
      final boundary = tester.renderObject<RenderBox>(
        find.descendant(
          of: find.byType(AppLiquidFill),
          matching: find.byType(RepaintBoundary),
        ),
      );
      expect(boundary.isRepaintBoundary, isTrue);
    });

    testWidgets('fills its box, clipped to the tile corners', (tester) async {
      await tester.pumpWidget(_host(_liquid()));

      expect(tester.getSize(find.byType(CustomPaint).last), _size);
      expect(
        _painter(tester).borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.tile)),
      );
      expect(_painter(tester).color, _color);
    });

    testWidgets('adds no semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_liquid()));

      expect(
        tester.getSemantics(find.byType(AppLiquidFill)),
        matchesSemantics(),
      );
      handle.dispose();
    });
  });
}
