import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/house_outline_painter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _label = 'Loading your home…';

Widget _host(
  Widget child, {
  bool disableAnimations = false,
  bool tickers = true,
  double width = 390,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? CompappTheme.light,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickers,
        child: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );
}

HouseOutlinePainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(AppHouseLoader),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HouseOutlinePainter,
      ),
    ),
  );
  return paint.painter! as HouseOutlinePainter;
}

void main() {
  group('AppHouseLoader', () {
    testWidgets('shows its label under the house', (tester) async {
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));

      expect(find.text(_label), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_label)).dy,
        greaterThan(tester.getBottomLeft(find.byType(FittedBox)).dy),
      );
      final text = tester.widget<Text>(find.text(_label));
      expect(text.style?.fontFamily, AppTypography.loaderLabel.fontFamily);
      expect(text.style?.color, CompappTheme.light.colorScheme.onSurface);
    });

    testWidgets('is one live region that names the loading once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));

      expect(find.bySemanticsLabel(_label), findsOneWidget);
      final node = tester.getSemantics(find.bySemanticsLabel(_label));
      expect(node.flagsCollection.isLiveRegion, isTrue);
      expect(node.label, _label);
      var children = 0;
      node.visitChildren((_) {
        children++;
        return true;
      });
      expect(children, 0);
      semantics.dispose();
    });

    testWidgets('marches the dashes and sweeps the band', (tester) async {
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));
      final painter = _painter(tester);

      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(AppMotion.loadingDash ~/ 4);
      expect(painter.march.value, closeTo(0.25, 0.01));
      expect(
        painter.scan!.value,
        closeTo(AppMotion.loadingScanCurve.transform(0.125), 0.01),
      );

      await tester.pump(AppMotion.loadingScan - AppMotion.loadingDash ~/ 4);
      expect(painter.scan!.value, closeTo(1, 0.01));
      await tester.pump(AppMotion.loadingScan ~/ 2);
      expect(painter.scan!.value, closeTo(0.5, 0.01));
    });

    testWidgets('runs no ticker under reduce motion, draws no band', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const AppHouseLoader(label: _label), disableAnimations: true),
      );

      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.binding.transientCallbackCount, 0);
      expect(_painter(tester).scan, isNull);
      expect(_painter(tester).march.value, 0);
    });

    testWidgets('stops when reduce motion turns on, starts when it turns off', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(
        _host(const AppHouseLoader(label: _label), disableAnimations: true),
      );
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));
      expect(tester.hasRunningAnimations, isTrue);
      expect(_painter(tester).scan, isNotNull);
    });

    testWidgets('does not tick with tickers off', (tester) async {
      await tester.pumpWidget(
        _host(const AppHouseLoader(label: _label), tickers: false),
      );
      await tester.pump(AppMotion.loadingDash ~/ 3);

      expect(tester.binding.transientCallbackCount, 0);
      expect(_painter(tester).march.value, 0);
    });

    testWidgets('only the outline repaints while it moves', (tester) async {
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));

      final boundary = find.ancestor(
        of: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is HouseOutlinePainter,
        ),
        matching: find.byType(RepaintBoundary),
      );
      expect(boundary, findsWidgets);
      expect(
        tester.renderObject<RenderRepaintBoundary>(boundary.first).size,
        tester.getSize(find.byType(FittedBox)),
      );
    });

    testWidgets('draws the house at its width, smaller in a narrow column', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const AppHouseLoader(label: _label)));
      expect(
        tester.getSize(find.byType(FittedBox)).width,
        AppSizes.houseLoaderWidth,
      );

      await tester.pumpWidget(
        _host(const AppHouseLoader(label: _label), width: 280),
      );
      final size = tester.getSize(find.byType(FittedBox));
      expect(size.width, 280);
      expect(
        size.aspectRatio,
        closeTo(_painter(tester).house.aspectRatio, 0.01),
      );
    });

    testWidgets('strokes in primary at night too', (tester) async {
      await tester.pumpWidget(
        _host(const AppHouseLoader(label: _label), theme: CompappTheme.dark),
      );

      expect(
        _painter(tester).strokeColor,
        CompappTheme.dark.colorScheme.primary,
      );
      expect(
        _painter(tester).faceColor,
        CompappTheme.dark.colorScheme.surface.withValues(
          alpha: AppDecor.wireFace,
        ),
      );
    });
  });
}
