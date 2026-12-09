import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The corner radius of a skeleton block, one per container step of the
/// radius tokens, so a skeleton matches the shape it stands in for.
enum AppSkeletonShape {
  /// `radius.pill`: a line of text, a chip, a button, or a circle when it is
  /// as wide as it is tall (an orb).
  pill,

  /// `radius.row`: a row or a field.
  row,

  /// `radius.tile`: a tile or a card.
  tile;

  double get radius => switch (this) {
    pill => AppRadius.pill,
    row => AppRadius.row,
    tile => AppRadius.tile,
  };
}

/// A placeholder block that mirrors a piece of a screen while it loads: a
/// rounded block of clay at `decor.skeleton` with a 1 px edge at
/// `decor.skeleton-edge`, and a shimmer that sweeps it (`motion.shimmer`).
///
/// It is [height] tall and [width] wide; a null [width] takes the width its
/// parent gives, so a block can fill a row or a grid cell. [shape] picks the
/// corner radius from the tokens. The app composes the blocks into the
/// skeleton of each screen.
///
/// Decorative: it is excluded from semantics, the screen's loader announces
/// the loading. Under reduce motion it stays at a fixed fill and no ticker
/// runs. Its ticker follows [TickerMode].
class AppSkeleton extends StatefulWidget {
  const new({
    required this.height,
    this.width,
    this.shape = AppSkeletonShape.pill,
    super.key,
  });

  final double height;
  final double? width;
  final AppSkeletonShape shape;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _shimmer;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    if (_reduced) {
      _shimmer?.dispose();
      _shimmer = null;
    } else {
      _shimmer ??= AnimationController(vsync: this, duration: AppMotion.shimmer)
        ..repeat();
    }
  }

  @override
  void dispose() {
    _shimmer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = Theme.of(context).colorScheme.surface;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
          child: CustomPaint(
            painter: _SkeletonPainter(
              shimmer: _shimmer,
              radius: widget.shape.radius,
              fill: clay.withValues(alpha: clay.a * AppDecor.skeleton),
              highlight: clay,
              edge: clay.withValues(alpha: clay.a * AppDecor.skeletonEdge),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the block: its fill, swept by the shimmer when [shimmer] runs, and
/// its edge inside the block, as a CSS `border-box` border.
///
/// The shimmer is the artboard's gradient: [fill] up to 30% of its line,
/// [highlight] at 50%, [fill] from 70%, drawn twice as wide as the block at
/// 100 degrees and tiled, moving two tiles to the right per loop.
class _SkeletonPainter extends CustomPainter {
  new({
    required this.shimmer,
    required this.radius,
    required this.fill,
    required this.highlight,
    required this.edge,
  }) : super(repaint: shimmer);

  final Animation<double>? shimmer;
  final double radius;
  final Color fill;
  final Color highlight;
  final Color edge;

  /// The CSS `linear-gradient(100deg, ...)` of the artboard: a hair off
  /// horizontal, pointing right and slightly down.
  static final Offset _direction = Offset.fromDirection(10 * math.pi / 180);

  /// Where the stops of the gradient sit along its line.
  static const List<double> _stops = [0.3, 0.5, 0.7];

  /// The gradient is as wide as two blocks (`background-size: 200%`).
  static const double _tileWidths = 2;

  /// It moves two tiles per loop (`background-position` from 200% to -200%).
  static const double _tilesPerLoop = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.shortestSide / 2)),
    );
    final paint = Paint()..color = fill;
    if (shimmer case final shimmer?) {
      final length =
          _tileWidths * size.width * _direction.dx +
          size.height * _direction.dy;
      final shift = shimmer.value * _tilesPerLoop * length;
      final start = Offset(shift - length, 0);
      paint.shader = ui.Gradient.linear(
        start,
        start + _direction * length,
        [fill, highlight, fill],
        _stops,
        TileMode.repeated,
      );
    }
    canvas
      ..drawRRect(box, paint)
      ..drawRRect(
        box.deflate(AppSizes.hairline / 2),
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.hairline,
      );
  }

  @override
  bool shouldRepaint(_SkeletonPainter oldDelegate) =>
      oldDelegate.shimmer != shimmer ||
      oldDelegate.radius != radius ||
      oldDelegate.fill != fill ||
      oldDelegate.highlight != highlight ||
      oldDelegate.edge != edge;
}
