import 'package:compapp_design/src/foundation/fit_word.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The test font draws every glyph as a square of the font size.
const _style = TextStyle(fontSize: 10);

Widget _host(Text text, {required double width}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: FitWord(child: text),
    ),
  ),
);

Widget _title(String title, {required double width}) =>
    _host(Text(title, style: _style), width: width);

void main() {
  testWidgets('a text whose longest word fits keeps its size', (tester) async {
    for (final width in [200.0, 50.0]) {
      await tester.pumpWidget(_title('abcde', width: width));

      expect(
        tester.getRect(find.text('abcde')),
        const Rect.fromLTWH(0, 0, 50, 10),
      );
      expect(tester.getSize(find.byType(FitWord)), const Size(50, 10));
    }
  });

  testWidgets('a word over the width by less than the precision tolerance '
      'keeps its size', (tester) async {
    // A fraction of a pixel in the word: scaling would round it up to 101.
    const text = Text('abcdefghij', style: TextStyle(fontSize: 10.04));
    await tester.pumpWidget(_host(text, width: 200));
    final word = tester.getSize(find.byType(FitWord)).width;
    expect(word, isNot(word.roundToDouble()));

    await tester.pumpWidget(
      _host(text, width: word - precisionErrorTolerance / 2),
    );

    expect(tester.getRect(find.text('abcdefghij')).width, closeTo(word, 0.001));
  });

  testWidgets('a word wider than the width shrinks the text just enough and '
      'stays whole', (tester) async {
    await tester.pumpWidget(_title('abcdefghij', width: 80));

    expect(tester.getSize(find.text('abcdefghij')), const Size(100, 10));
    expect(
      tester.getRect(find.text('abcdefghij')),
      const Rect.fromLTWH(0, 0, 80, 8),
    );
    expect(tester.getSize(find.byType(FitWord)), const Size(80, 8));
    expect(
      find.byType(FitWord),
      paints
        ..something(
          (method, arguments) =>
              method == #transform &&
              (arguments.first as Float64List)[0] == 0.8,
        )
        ..paragraph(),
    );
  });

  testWidgets('several words still wrap onto lines', (tester) async {
    await tester.pumpWidget(_title('ab cd ef', width: 60));

    expect(tester.getSize(find.byType(FitWord)), const Size(60, 20));

    await tester.pumpWidget(_title('abcdefghij kl mn', width: 80));

    expect(tester.getSize(find.text('abcdefghij kl mn')), const Size(100, 20));
    expect(tester.getSize(find.byType(FitWord)), const Size(80, 16));
  });

  testWidgets('dry layout and intrinsic heights agree with the real layout', (
    tester,
  ) async {
    for (final (title, size) in const [
      ('ab cd ef gh', Size(80, 20)),
      ('abcdefghij kl mn', Size(80, 16)),
    ]) {
      await tester.pumpWidget(_title(title, width: 80));
      final box = tester.renderObject<RenderBox>(find.byType(FitWord));

      expect(box.size, size);
      expect(box.getDryLayout(const BoxConstraints(maxWidth: 80)), size);
      expect(box.getMinIntrinsicHeight(80), size.height);
      expect(box.getMaxIntrinsicHeight(80), size.height);
    }
  });

  testWidgets('a tap lands on the shrunk text where it is drawn', (
    tester,
  ) async {
    var taps = 0;
    final recognizer = TapGestureRecognizer()..onTap = () => taps++;
    addTearDown(recognizer.dispose);
    await tester.pumpWidget(
      _host(
        Text.rich(
          TextSpan(
            text: 'abcdefghij ',
            children: [TextSpan(text: 'kl', recognizer: recognizer)],
          ),
          style: _style,
        ),
        width: 50,
      ),
    );

    // The second line is drawn from 5 to 10, inside the first one unscaled.
    await tester.tapAt(const Offset(5, 7.5));

    expect(taps, 1);
  });
}
