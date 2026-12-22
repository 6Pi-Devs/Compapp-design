import 'dart:math' as math;

import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Set<WidgetState> _selected = {WidgetState.selected};
const Set<WidgetState> _disabled = {WidgetState.disabled};

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
);

void main() {
  for (final (name, theme) in [
    ('light', CompappTheme.light),
    ('dark', CompappTheme.dark),
  ]) {
    group('surface themes ($name)', () {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;

      test('a tooltip is an inverse pill, 32 tall, clear of a 48 button', () {
        final tooltip = theme.tooltipTheme;
        final decoration = tooltip.decoration! as BoxDecoration;

        expect(decoration.color, scheme.inverseSurface);
        expect(
          decoration.borderRadius,
          const BorderRadius.all(Radius.circular(AppRadius.pill)),
        );
        expect(tooltip.textStyle!.color, scheme.onInverseSurface);
        expect(
          tooltip.textStyle!.fontSize,
          theme.textTheme.labelSmall!.fontSize,
        );
        expect(tooltip.constraints, const BoxConstraints(minHeight: 32));
        expect(tooltip.verticalOffset, 32);
        _expectContrast(
          tooltip.textStyle!.color!,
          scheme.inverseSurface,
          'tooltip',
        );
      });

      test('the app bar sits on Air with ink content and the title style', () {
        final bar = theme.appBarTheme;

        expect(bar.backgroundColor, colors.air);
        expect(bar.foregroundColor, scheme.onSurface);
        expect(bar.surfaceTintColor, Colors.transparent);
        expect(bar.titleTextStyle?.fontSize, AppTypography.title.fontSize);
        expect(bar.titleTextStyle?.color, scheme.onSurface);
      });

      test('the navigation bar is Clay with an edged primary-soft pill', () {
        final bar = theme.navigationBarTheme;

        expect(bar.backgroundColor, scheme.surfaceContainerLowest);
        expect(bar.indicatorColor, scheme.primaryContainer);
        expect(
          bar.indicatorShape,
          StadiumBorder(
            side: BorderSide(
              color: scheme.primary,
              width: AppSizes.borderEmphasis,
            ),
          ),
        );
        expect(bar.iconTheme!.resolve(_selected)!.color, scheme.onSurface);
        expect(bar.iconTheme!.resolve({})!.color, scheme.onSurfaceVariant);
        expect(bar.iconTheme!.resolve({})!.size, AppSizes.glyphNav);
        final label = bar.labelTextStyle!.resolve({})!;
        expect(label.fontSize, AppTypography.navLabel.fontSize);
        _expectContrast(label.color!, scheme.surfaceContainerLowest, 'label');
        _expectContrast(
          bar.labelTextStyle!.resolve(_selected)!.color!,
          scheme.surfaceContainerLowest,
          'selected label',
        );
      });

      test('dialogs and pickers are Clay with radius.sheet', () {
        expect(
          theme.dialogTheme.backgroundColor,
          scheme.surfaceContainerLowest,
        );
        expect(theme.dialogTheme.shape, _sheetShape);
        expect(
          theme.datePickerTheme.backgroundColor,
          scheme.surfaceContainerLowest,
        );
        expect(theme.datePickerTheme.shape, _sheetShape);
        expect(
          theme.timePickerTheme.backgroundColor,
          scheme.surfaceContainerLowest,
        );
        expect(theme.timePickerTheme.shape, _sheetShape);
        _expectContrast(
          theme.dialogTheme.contentTextStyle!.color!,
          scheme.surfaceContainerLowest,
          'dialog message',
        );
      });

      test('bottom sheets are Clay with radius.sheet top corners', () {
        final sheet = theme.bottomSheetTheme;

        expect(sheet.backgroundColor, scheme.surfaceContainerLowest);
        expect(sheet.modalBackgroundColor, scheme.surfaceContainerLowest);
        expect(
          sheet.shape,
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
        );
        expect(
          sheet.dragHandleSize,
          const Size(AppSizes.sheetHandleWidth, AppSizes.sheetHandleHeight),
        );
      });

      test('snackbars float on the inverse surface, rounded by radius.row', () {
        final bar = theme.snackBarTheme;

        expect(bar.behavior, SnackBarBehavior.floating);
        expect(bar.backgroundColor, scheme.inverseSurface);
        expect(
          bar.shape,
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.row)),
          ),
        );
        _expectContrast(
          bar.contentTextStyle!.color!,
          scheme.inverseSurface,
          'message',
        );
        _expectContrast(bar.actionTextColor!, scheme.inverseSurface, 'action');
        _expectContrast(
          Color.alphaBlend(bar.disabledActionTextColor!, scheme.inverseSurface),
          scheme.inverseSurface,
          'disabled action',
        );
      });

      test('cards and menus are Clay', () {
        expect(theme.cardTheme.color, scheme.surfaceContainerLowest);
        expect(theme.cardTheme.elevation, 0);
        expect(
          theme.cardTheme.shape,
          RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(AppRadius.tile),
            ),
            side: BorderSide(color: scheme.outlineVariant),
          ),
        );
        expect(theme.popupMenuTheme.color, scheme.surfaceContainerLowest);
        expect(theme.dividerTheme.color, scheme.outlineVariant);
      });

      test('segmented buttons select in primary-soft, not in mint', () {
        final style = theme.segmentedButtonTheme.style!;

        expect(
          style.backgroundColor!.resolve(_selected),
          scheme.primaryContainer,
        );
        expect(
          style.backgroundColor!.resolve({}),
          scheme.surfaceContainerLowest,
        );
        expect(style.shape!.resolve({}), const StadiumBorder());
        expect(style.side!.resolve({})!.color, scheme.outline);
        for (final states in [<WidgetState>{}, _selected, _disabled]) {
          _expectContrast(
            style.foregroundColor!.resolve(states)!,
            style.backgroundColor!.resolve(states)!,
            'segment $states',
          );
        }
      });

      test('the floating action button is a primary circle', () {
        final fab = theme.floatingActionButtonTheme;

        expect(fab.backgroundColor, scheme.primary);
        expect(fab.foregroundColor, scheme.onPrimary);
        expect(fab.shape, const StadiumBorder());
      });

      test('progress tracks are primary-soft, not mint', () {
        expect(theme.progressIndicatorTheme.color, scheme.primary);
        expect(
          theme.progressIndicatorTheme.linearTrackColor,
          scheme.primaryContainer,
        );
      });

      testWidgets('a raw AlertDialog draws Clay with radius.sheet', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const AlertDialog(
              title: Text('Title'),
              content: Text('Message'),
            ),
          ),
        );

        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Material),
          ),
        );
        expect(material.color, scheme.surfaceContainerLowest);
        expect(material.shape, _sheetShape);
      });

      testWidgets('a raw SnackBar floats', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Saved'))),
                  child: const Text('Show'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();

        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          ),
        );
        expect(material.color, scheme.inverseSurface);
        expect(material.shape, theme.snackBarTheme.shape);
      });
    });
  }
}

void _expectContrast(Color fg, Color bg, String what) {
  final la = fg.computeLuminance();
  final lb = bg.computeLuminance();
  final ratio = (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  expect(ratio, greaterThanOrEqualTo(4.5), reason: what);
}
