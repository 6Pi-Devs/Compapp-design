import 'package:compapp_design/src/foundation/text_scale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Grows text by [extra] logical pixels a size step: the bigger the text, the
/// more it grows, so the scale it reaches depends on the font size.
class _SteppedScaler extends TextScaler {
  const new(this.extra);

  final double extra;

  @override
  double scale(double fontSize) => fontSize + extra * (fontSize / 10).floor();

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  TextScaler clamp({
    double minScaleFactor = 0,
    double maxScaleFactor = 1.0 / 0,
  }) => this;

  @override
  bool operator ==(Object other) =>
      other is _SteppedScaler && other.extra == extra;

  @override
  int get hashCode => extra.hashCode;
}

Future<bool> _ask(
  WidgetTester tester,
  TextScaler scaler,
  double threshold, {
  required double probe,
}) async {
  late bool answer;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: scaler),
      child: Builder(
        builder: (context) {
          answer = TextScale.atLeast(context, threshold, probe: probe);
          return const SizedBox();
        },
      ),
    ),
  );
  return answer;
}

void main() {
  test('the two breakpoints', () {
    expect(TextScale.large, 1.3);
    expect(TextScale.extraLarge, 1.5);
  });

  group('with a linear scaler', () {
    for (final threshold in [TextScale.large, TextScale.extraLarge]) {
      for (final probe in [12.0, 14.0, 28.0]) {
        testWidgets('$threshold at a probe of $probe: below, at and above', (
          tester,
        ) async {
          Future<bool> at(double scale) =>
              _ask(tester, TextScaler.linear(scale), threshold, probe: probe);

          expect(await at(threshold - 0.01), isFalse);
          expect(await at(threshold), isTrue);
          expect(await at(threshold + 0.01), isTrue);
        });
      }
    }

    testWidgets('no scaling is below both breakpoints', (tester) async {
      for (final threshold in [TextScale.large, TextScale.extraLarge]) {
        expect(
          await _ask(tester, TextScaler.noScaling, threshold, probe: 14),
          isFalse,
        );
      }
    });
  });

  group('with a non-linear scaler', () {
    testWidgets('the ratio is taken at the font size of the probe', (
      tester,
    ) async {
      const scaler = _SteppedScaler(1);

      // 12 -> 13 (1.083), 28 -> 30 (1.071), 40 -> 44 (1.1): ratio differs.
      expect(scaler.scale(12) / 12, isNot(scaler.scale(40) / 40));
      expect(
        await _ask(tester, const _SteppedScaler(4), 1.3, probe: 12),
        isTrue,
      );
      expect(
        await _ask(tester, const _SteppedScaler(4), 1.3, probe: 9),
        isFalse,
      );
    });

    testWidgets('a probe of 1 would answer differently', (tester) async {
      const scaler = _SteppedScaler(4);

      expect(scaler.scale(1) / 1, 1);
      expect(await _ask(tester, scaler, 1.3, probe: 12), isTrue);
    });

    testWidgets('exactly at the threshold counts', (tester) async {
      const scaler = _SteppedScaler(3);

      expect(scaler.scale(10) / 10, closeTo(1.3, 1e-12));
      expect(await _ask(tester, scaler, 1.3, probe: 10), isTrue);
      expect(await _ask(tester, scaler, 1.31, probe: 10), isFalse);
    });
  });
}
