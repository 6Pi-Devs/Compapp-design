import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/clay_group_scope.dart';
import 'package:compapp_design/src/foundation/clay_row_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

const _contentKey = Key('content');
const _content = SizedBox(key: _contentKey, height: 40);

Finder get _decorated => find.descendant(
  of: find.byType(ClayRowSurface),
  matching: find.byType(DecoratedBox),
);

void main() {
  for (final (name, theme) in [
    ('light', CompappTheme.light),
    ('dark', CompappTheme.dark),
  ]) {
    testWidgets('alone it is a Clay row with the inset around it ($name)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const ClayRowSurface(child: _content), theme: theme),
      );
      final decoration =
          tester.widget<DecoratedBox>(_decorated).decoration as BoxDecoration;
      final scheme = theme.colorScheme;

      expect(decoration.color, scheme.surfaceContainerLowest);
      expect(decoration.border, Border.all(color: scheme.outlineVariant));
      expect(decoration.boxShadow, AppShadows.clayFor(theme.brightness));
      expect(
        decoration.borderRadius,
        const BorderRadius.all(Radius.circular(AppRadius.row)),
      );
      final row = tester.getRect(find.byType(ClayRowSurface));
      final content = tester.getRect(find.byKey(_contentKey));
      expect(content.left - row.left, AppSpacing.sm + AppSpacing.xs);
      expect(content.top - row.top, AppSpacing.xs);
      expect(row.height, 40 + 2 * AppSpacing.xs);
    });
  }

  testWidgets('high contrast gives the row an ink-muted boundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      AppAccessibilityScope(
        highContrast: true,
        child: host(const ClayRowSurface(child: _content)),
      ),
    );
    final decoration =
        tester.widget<DecoratedBox>(_decorated).decoration as BoxDecoration;

    expect(
      decoration.border,
      Border.all(color: CompappTheme.light.colorScheme.outline),
    );
  });

  testWidgets('inside a Clay group it paints nothing and adds no padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const ClayGroupScope(child: ClayRowSurface(child: _content))),
    );

    expect(_decorated, findsNothing);
    expect(
      tester.getRect(find.byKey(_contentKey)),
      tester.getRect(find.byType(ClayRowSurface)),
    );
  });

  testWidgets('AppClay is a Clay group for the rows in it', (tester) async {
    await tester.pumpWidget(
      host(const AppClay(child: ClayRowSurface(child: _content))),
    );

    expect(_decorated, findsNothing);
  });

  testWidgets('a scope reports itself and nothing outside it does', (
    tester,
  ) async {
    late bool inside;
    late bool outside;
    await tester.pumpWidget(
      host(
        Column(
          children: [
            Builder(
              builder: (context) {
                outside = ClayGroupScope.of(context);
                return const SizedBox();
              },
            ),
            ClayGroupScope(
              child: Builder(
                builder: (context) {
                  inside = ClayGroupScope.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );

    expect(outside, isFalse);
    expect(inside, isTrue);
  });
}
