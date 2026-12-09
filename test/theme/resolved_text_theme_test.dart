import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const display = 'packages/compapp_design/Unbounded';
  const body = 'packages/compapp_design/Figtree';
  const mapped = {
    'displayLarge',
    'displayMedium',
    'headlineSmall',
    'titleLarge',
  };

  for (final (name, theme) in [
    ('light', CompappTheme.light),
    ('dark', CompappTheme.dark),
  ]) {
    group('resolved text theme ($name)', () {
      late TextTheme text;

      Future<void> pump(WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) {
                text = Theme.of(context).textTheme;
                return const SizedBox();
              },
            ),
          ),
        );
      }

      Map<String, TextStyle?> slots() => {
        'displayLarge': text.displayLarge,
        'displayMedium': text.displayMedium,
        'displaySmall': text.displaySmall,
        'headlineLarge': text.headlineLarge,
        'headlineMedium': text.headlineMedium,
        'headlineSmall': text.headlineSmall,
        'titleLarge': text.titleLarge,
        'titleMedium': text.titleMedium,
        'titleSmall': text.titleSmall,
        'bodyLarge': text.bodyLarge,
        'bodyMedium': text.bodyMedium,
        'bodySmall': text.bodySmall,
        'labelLarge': text.labelLarge,
        'labelMedium': text.labelMedium,
        'labelSmall': text.labelSmall,
      };

      testWidgets('only the four mapped title slots use Unbounded', (
        tester,
      ) async {
        await pump(tester);

        for (final MapEntry(key: slot, value: style) in slots().entries) {
          expect(
            style?.fontFamily,
            mapped.contains(slot) ? display : body,
            reason: slot,
          );
        }
      });

      testWidgets('no slot sets a font variation', (tester) async {
        await pump(tester);

        for (final MapEntry(key: slot, value: style) in slots().entries) {
          expect(style?.fontVariations ?? const [], isEmpty, reason: slot);
        }
      });

      testWidgets('mapped styles resolve the spec tracking', (tester) async {
        await pump(tester);

        expect(text.displayLarge?.letterSpacing, -3);
        expect(text.displayMedium?.letterSpacing, -1);
        expect(text.headlineSmall?.letterSpacing, 0);
        expect(text.titleLarge?.letterSpacing, 0);
        expect(text.bodyLarge?.letterSpacing, 0);
        expect(text.bodyMedium?.letterSpacing, 0);
        expect(text.bodySmall?.letterSpacing, 0);
        expect(text.labelLarge?.letterSpacing, 0);
        expect(text.labelMedium?.letterSpacing, 0);
      });

      testWidgets('every slot is 12 px or larger, the floor of reading text', (
        tester,
      ) async {
        await pump(tester);

        final small = [
          for (final MapEntry(key: slot, value: style) in slots().entries)
            if (style!.fontSize! < 12) slot,
        ];
        expect(small, isEmpty);
        expect(text.labelSmall?.fontSize, AppTypography.navLabel.fontSize);
        expect(text.labelSmall?.letterSpacing, 0);
      });
    });
  }
}
