import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The keyboard focus ring of every component, written once: 2 px of ink
/// (`colorScheme.onSurface`) outside [child], following its shape with
/// [radius], while [node] holds the primary focus and the person is using a
/// keyboard (`FocusHighlightMode.traditional`).
///
/// It only paints: it creates no `Focus`, so the owner attaches [node]. The
/// layout and the hit testing are [child]'s own, and the ring takes
/// `AppSizes.borderEmphasis` of room outside it.
class FocusRing extends StatefulWidget {
  const new({
    required this.node,
    required this.radius,
    required this.child,
    this.ringKey,
    super.key,
  });

  final FocusNode node;

  /// The corner radius of [child]'s shape.
  final Radius radius;
  final Widget child;

  /// The key of the ring while it is shown. The keyed box is [child] grown
  /// by the ring on every side.
  final Key? ringKey;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    widget.node.addListener(_update);
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
    _show = _shown;
  }

  @override
  void didUpdateWidget(FocusRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node != widget.node) {
      oldWidget.node.removeListener(_update);
      widget.node.addListener(_update);
      _show = _shown;
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    widget.node.removeListener(_update);
    super.dispose();
  }

  bool get _shown =>
      widget.node.hasPrimaryFocus &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  void _onHighlightMode(FocusHighlightMode mode) => _update();

  void _update() {
    if (_shown != _show) setState(() => _show = _shown);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (_show)
          Positioned(
            left: -AppSizes.borderEmphasis,
            top: -AppSizes.borderEmphasis,
            right: -AppSizes.borderEmphasis,
            bottom: -AppSizes.borderEmphasis,
            child: IgnorePointer(
              child: CustomPaint(
                key: widget.ringKey,
                painter: _RingPainter(
                  radius: widget.radius,
                  ink: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({required this.radius, required this.ink});

  final Radius radius;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    // The canvas is the child grown by the ring on every side. A stroke is
    // centered on its path: the shape inflated by half the width puts all of
    // the ring outside it.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(AppSizes.borderEmphasis),
        radius,
      ).inflate(AppSizes.borderEmphasis / 2),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.borderEmphasis,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.radius != radius || old.ink != ink;
}
