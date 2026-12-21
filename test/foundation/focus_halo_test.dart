import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/focus_halo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/host.dart';

const Key _child = Key('child');
const Color _band = Color(0xFF00FF00);

Widget _halo({required bool focused}) => Padding(
  padding: const EdgeInsets.all(AppSpacing.md),
  child: Align(
    alignment: AlignmentDirectional.topStart,
    child: FocusHalo(
      focused: focused,
      color: _band,
      radius: AppRadius.row,
      child: const SizedBox(key: _child, width: 120, height: 48),
    ),
  ),
);

Finder get _bandBox => find.descendant(
  of: find.byType(FocusHalo),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        (widget.decoration as BoxDecoration).color == _band,
  ),
);

void main() {
  testWidgets('draws no band while not focused', (tester) async {
    await tester.pumpWidget(host(_halo(focused: false)));

    expect(_bandBox, findsNothing);
  });

  testWidgets('draws a band size.focus-ring wide around the child, '
      'following its corners', (tester) async {
    await tester.pumpWidget(host(_halo(focused: true)));

    final child = tester.getRect(find.byKey(_child));
    expect(tester.getRect(_bandBox), child.inflate(AppSizes.focusRing));
    final decoration =
        tester.widget<DecoratedBox>(_bandBox).decoration as BoxDecoration;
    expect(
      decoration.borderRadius,
      BorderRadius.circular(AppRadius.row + AppSizes.focusRing),
    );
    expect(tester.getSize(find.byType(FocusHalo)), child.size);
  });
}
