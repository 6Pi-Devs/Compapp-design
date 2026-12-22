import 'package:compapp_design/src/foundation/title_action.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The test font draws every glyph as a square of the font size, so the sizes
// below are exact: "ab cd" is 50 wide on one line and 20 at its longest word.
const _fontSize = 10.0;
const _spacing = 8.0;
// A leading box and its gap, beside the 200 the title and the action share.
const _leading = SizedBox(key: Key('leading'), width: 40, height: 40);
const _leadingSpacing = 10.0;
const _before = 50.0;

Widget _text(String text, Key key) => Text(
  text,
  key: key,
  style: const TextStyle(fontSize: _fontSize),
);

Widget _host({
  required String title,
  required String action,
  double width = 200 + _before,
  TextDirection direction = TextDirection.ltr,
}) => Directionality(
  textDirection: direction,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: TitleAction(
        leading: _leading,
        leadingSpacing: _leadingSpacing,
        spacing: _spacing,
        textDirection: direction,
        title: _text(title, const Key('title')),
        action: _text(action, const Key('action')),
      ),
    ),
  ),
);

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(Key(key)));

void main() {
  testWidgets('a title that fits beside the action stays on one line', (
    tester,
  ) async {
    await tester.pumpWidget(_host(title: 'abcdefghij', action: 'xy'));

    expect(_rect(tester, 'title').height, _fontSize);
    expect(_rect(tester, 'action').height, _fontSize);
    expect(_rect(tester, 'action').width, 20);
    expect(_rect(tester, 'action').right, 200 + _before);
  });

  testWidgets('gives the title more than half of the width when the action '
      'is short, which an even split would not', (tester) async {
    // Even halves are 96: the 11 letter title would break inside its word.
    await tester.pumpWidget(_host(title: 'abcdefghijk', action: 'xy'));

    expect(_rect(tester, 'title').height, _fontSize);
  });

  testWidgets(
    'a long title wraps at its words and the action keeps its width',
    (tester) async {
      await tester.pumpWidget(
        _host(title: 'abcdef ghi jkl mno', action: 'xyz uvw'),
      );

      expect(_rect(tester, 'title').height, 2 * _fontSize);
      expect(
        _rect(tester, 'title').width,
        lessThanOrEqualTo(200 - 70 - _spacing),
      );
      expect(_rect(tester, 'action').width, 70);
      expect(_rect(tester, 'action').height, _fontSize);
    },
  );

  testWidgets('a long action wraps at its words and leaves the title '
      'its share', (tester) async {
    await tester.pumpWidget(
      _host(title: 'abcdef ghi jkl mno', action: 'aaaa bbbb cccc dddd'),
    );

    final action = _rect(tester, 'action');
    expect(action.height, greaterThan(_fontSize));
    expect(action.width, greaterThanOrEqualTo(40));
    expect(action.width, lessThanOrEqualTo(0.4 * (200 - _spacing) + 0.01));
    expect(
      _rect(tester, 'title').right + _spacing,
      lessThanOrEqualTo(action.left + 0.01),
    );
  });

  testWidgets('mirrors in right-to-left text', (tester) async {
    await tester.pumpWidget(
      _host(title: 'abcdefghij', action: 'xy', direction: TextDirection.rtl),
    );

    expect(_rect(tester, 'action').left, 0);
    expect(_rect(tester, 'title').right, 200);
    expect(_rect(tester, 'leading').right, 200 + _before);
  });

  testWidgets('a title whose word does not fit beside the action goes under, '
      'at full width', (tester) async {
    await tester.pumpWidget(
      _host(title: 'abcdefghijklmnopqrstu', action: 'xy'),
    );

    expect(
      _rect(tester, 'title'),
      const Rect.fromLTWH(0, 40 + _leadingSpacing, 200 + _before, _fontSize),
    );
    expect(_rect(tester, 'leading').topLeft, Offset.zero);
    expect(_rect(tester, 'action'), const Rect.fromLTWH(230, 15, 20, 10));

    final box = tester.renderObject<RenderBox>(find.byType(TitleAction));
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 250)), box.size);
    expect(box.getMinIntrinsicHeight(250), box.size.height);
    expect(box.getMaxIntrinsicHeight(250), box.size.height);
  });

  testWidgets('only the title moves: a long action keeps its width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(title: 'abcdefghijklmnopqrstu', action: 'aaaa bbbb cccc dddd'),
    );

    final action = _rect(tester, 'action');
    expect(action.width, closeTo(0.4 * (200 - _spacing), 0.01));
    expect(action.right, 200 + _before);
    expect(_rect(tester, 'title').top, greaterThanOrEqualTo(action.bottom));
  });

  testWidgets('at its minimum width no word of the action breaks', (
    tester,
  ) async {
    await tester.pumpWidget(_host(title: 'abcdefghijk', action: 'uvwxyzuvwx'));
    final box = tester.renderObject<RenderBox>(find.byType(TitleAction));
    final width = box.getMinIntrinsicWidth(double.infinity);
    expect(width, _before + 100);

    await tester.pumpWidget(
      _host(title: 'abcdefghijk', action: 'uvwxyzuvwx', width: width),
    );

    expect(
      _rect(tester, 'action'),
      const Rect.fromLTWH(_before, 15, 100, _fontSize),
    );
    expect(_rect(tester, 'title').top, 40 + _leadingSpacing);
  });

  testWidgets('answers intrinsic sizes and a loose width', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: IntrinsicWidth(
            child: TitleAction(
              leading: _leading,
              leadingSpacing: _leadingSpacing,
              spacing: _spacing,
              textDirection: TextDirection.ltr,
              title: _text('ab cd', const Key('title')),
              action: _text('xy', const Key('action')),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(TitleAction)),
      const Size(_before + 50 + _spacing + 20, 40),
    );
  });
}
