import 'package:compapp_design/src/foundation/title_buttons.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _leading = Key('leading');
const _title = Key('title');
const _trailing = Key('trailing');

// The test font draws every glyph as a square of the font size.
Widget _host(
  String title, {
  double width = 200,
  bool stacked = false,
  TextDirection direction = TextDirection.ltr,
  bool leading = true,
  bool trailing = true,
}) => Directionality(
  textDirection: direction,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: TitleButtons(
        stacked: stacked,
        spacing: 10,
        textDirection: direction,
        leading: leading
            ? const SizedBox(key: _leading, width: 40, height: 40)
            : null,
        title: Text(title, key: _title, style: const TextStyle(fontSize: 10)),
        trailing: trailing
            ? const SizedBox(key: _trailing, width: 60, height: 40)
            : null,
      ),
    ),
  ),
);

void main() {
  testWidgets('the title takes the width between the two, centred', (
    tester,
  ) async {
    await tester.pumpWidget(_host('ab cd'));

    expect(
      tester.getRect(find.byKey(_title)),
      const Rect.fromLTWH(50, 15, 80, 10),
    );
    expect(tester.getTopLeft(find.byKey(_trailing)), const Offset(140, 0));
  });

  testWidgets('the trailing child goes under, at the end, when stacked or '
      'when a word does not fit between the two', (tester) async {
    for (final host in [_host('ab', stacked: true), _host('abcdefghij')]) {
      await tester.pumpWidget(host);

      expect(tester.getSize(find.byKey(_title)).width, 150);
      expect(tester.getTopLeft(find.byKey(_trailing)), const Offset(140, 50));
      expect(tester.getSize(find.byType(TitleButtons)).height, 90);
    }
  });

  testWidgets('the title goes under, at full width, when a word does not fit '
      'beside the leading child', (tester) async {
    await tester.pumpWidget(_host('abcdefghijklmnopq'));

    expect(
      tester.getRect(find.byKey(_title)),
      const Rect.fromLTWH(0, 50, 200, 10),
    );
    expect(tester.getTopLeft(find.byKey(_leading)), Offset.zero);
    expect(tester.getTopLeft(find.byKey(_trailing)), const Offset(140, 70));
    expect(tester.getSize(find.byType(TitleButtons)).height, 110);
  });

  testWidgets('without a trailing child the title takes all the width after '
      'the leading one', (tester) async {
    await tester.pumpWidget(_host('ab', trailing: false));

    expect(
      tester.getRect(find.byKey(_title)),
      const Rect.fromLTWH(50, 15, 150, 10),
    );
    expect(tester.getSize(find.byType(TitleButtons)).height, 40);
  });

  testWidgets('without a leading child the title starts at the edge, and keeps '
      'its row when the trailing one goes under', (tester) async {
    await tester.pumpWidget(_host('ab', leading: false));

    expect(
      tester.getRect(find.byKey(_title)),
      const Rect.fromLTWH(0, 15, 130, 10),
    );

    for (final title in ['abcdefghijklmn', 'abcdefghijklmnopqrstu']) {
      await tester.pumpWidget(_host(title, leading: false));

      expect(tester.getTopLeft(find.byKey(_title)), Offset.zero);
      expect(tester.getSize(find.byKey(_title)).width, 200);
      expect(
        tester.getTopLeft(find.byKey(_trailing)).dy,
        tester.getSize(find.byKey(_title)).height + 10,
      );
      final box = tester.renderObject<RenderBox>(find.byType(TitleButtons));
      expect(box.getDryLayout(const BoxConstraints(maxWidth: 200)), box.size);
    }
  });

  testWidgets('a hyphenated word counts as one, so it is kept whole', (
    tester,
  ) async {
    await tester.pumpWidget(_host('abcdefghij-klmnopq', trailing: false));

    expect(
      tester.getRect(find.byKey(_title)),
      const Rect.fromLTWH(0, 50, 200, 10),
    );
  });

  testWidgets('mirrors in right-to-left text', (tester) async {
    await tester.pumpWidget(_host('ab', direction: TextDirection.rtl));

    expect(tester.getTopLeft(find.byKey(_leading)).dx, 160);
    expect(tester.getTopLeft(find.byKey(_title)).dx, 70);
    expect(tester.getTopLeft(find.byKey(_trailing)).dx, 0);
  });

  testWidgets('dry layout and intrinsics agree with the real layout', (
    tester,
  ) async {
    for (final title in ['ab cd', 'abcdefghij', 'abcdefghijklmnopq']) {
      await tester.pumpWidget(_host(title));
      final box = tester.renderObject<RenderBox>(find.byType(TitleButtons));

      expect(box.getDryLayout(const BoxConstraints(maxWidth: 200)), box.size);
      expect(box.getMinIntrinsicHeight(200), box.size.height);
      expect(box.getMaxIntrinsicHeight(200), box.size.height);
    }
  });
}
