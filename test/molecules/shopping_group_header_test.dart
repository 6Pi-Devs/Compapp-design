import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/bundled_fonts.dart';
import '../helpers/host.dart';

void main() {
  testWidgets('shows the title in font.title, ink', (tester) async {
    await tester.pumpWidget(host(const ShoppingGroupHeader(title: 'Bought')));

    final text = tester.widget<Text>(find.text('Bought'));
    expect(text.style?.fontFamily, AppTypography.title.fontFamily);
    expect(text.style?.fontSize, AppTypography.title.fontSize);
    expect(text.style?.fontWeight, AppTypography.title.fontWeight);
    expect(text.style?.color, CompappTheme.light.colorScheme.onSurface);
    expect(find.byKey(const Key('shopping.header')), findsOneWidget);
  });

  testWidgets('is a heading node named by its title', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const ShoppingGroupHeader(title: 'Bought')));

    expect(
      tester.getSemantics(find.text('Bought')),
      isSemantics(label: 'Bought', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('two headers in one list keep apart', (tester) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: [
            ShoppingGroupHeader(title: 'To buy'),
            ShoppingGroupHeader(title: 'Bought'),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('shopping.header')), findsNWidgets(2));
  });

  group('large text', () {
    setUpAll(loadBundledFonts);

    testWidgets('a long title wraps at 2.0 without overflow', (tester) async {
      const title = 'Comprado esta semana por toda la casa';
      await tester.pumpWidget(
        host(const ShoppingGroupHeader(title: title), textScale: 2),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.text(title)).height,
        greaterThan(2 * 24 * 2 - 1),
        reason: 'two lines of 24 at twice the size',
      );
    });
  });

  test('needs a title', () {
    expect(() => ShoppingGroupHeader(title: ''), throwsAssertionError);
  });
}
