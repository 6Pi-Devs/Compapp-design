import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which setting asks to reduce motion in a [transitionHost].
enum ReduceMotion { off, android, scope }

/// A bare page at the top left corner of the screen, the same tree for every
/// setting so a change of [motion] or [ticking] keeps the state below it.
Widget transitionHost(
  Widget child, {
  ReduceMotion motion = ReduceMotion.off,
  bool ticking = true,
  TextDirection direction = TextDirection.ltr,
}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: motion == ReduceMotion.android),
    child: AppAccessibilityScope(
      reduceMotion: motion == ReduceMotion.scope ? true : null,
      child: Directionality(
        textDirection: direction,
        child: TickerMode(
          enabled: ticking,
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
}

/// A stateful child with a label, a size, a tap and a focus node.
class ProbeBox extends StatefulWidget {
  const new(
    this.label, {
    this.height = 100,
    this.width = 200,
    this.onTap,
    this.focusNode,
    super.key,
  });

  final String label;
  final double height;
  final double width;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  @override
  State<ProbeBox> createState() => ProbeBoxState();
}

class ProbeBoxState extends State<ProbeBox> {
  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: widget.focusNode,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Text(widget.label),
        ),
      ),
    );
  }
}

Finder probe(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(ProbeBox));

ProbeBoxState probeState(WidgetTester tester, String label) =>
    tester.state<ProbeBoxState>(probe(label));

double probeTop(WidgetTester tester, String label) =>
    tester.getTopLeft(probe(label)).dy;

double opacityOf(WidgetTester tester, String label) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(label), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

/// Lets a run that has reached its end finish, one tick later, and checks that
/// nothing goes on.
Future<void> expectAtRest(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1));
  expect(tester.binding.transientCallbackCount, 0);
  expect(tester.binding.hasScheduledFrame, isFalse);
}
