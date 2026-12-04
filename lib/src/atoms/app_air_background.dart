import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:flutter/material.dart';

/// Air, the ground of every screen: the air colour (`colorScheme.surface`)
/// with four soft pools of light, peach top left, lilac right, sky lower left
/// and butter bottom right. It fills its parent and paints [child], if any,
/// on top.
///
/// The pools are radial gradients, with no blur filter and no shader, painted
/// once inside a `RepaintBoundary`: nothing is painted per frame. It is
/// decorative and excluded from semantics; [child] keeps its own. With reduce
/// transparency or high contrast it is the plain air colour.
class AppAirBackground extends StatelessWidget {
  const new({this.child, super.key});

  /// What sits on the air, such as a page. Only ink and ink-muted text may
  /// sit on it directly.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ground = Theme.of(context).colorScheme.surface;
    final plain =
        AccessibilityPreferences.highContrastOf(context) ||
        AccessibilityPreferences.reduceTransparencyOf(context);

    final air = plain
        ? ColoredBox(color: ground)
        : RepaintBoundary(
            child: CustomPaint(
              painter: _AirPainter(ground: ground, lights: _lights(context)),
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(child: air),
        ?child,
      ],
    );
  }
}

/// One pool of light, placed on the 390 x 844 phone of the Glasshouse
/// artboards: a disc of [radius] around [center], softened by a blur of
/// [sigma], as the canvas draws it (`filter: blur`).
class _Pool {
  const new(this.center, this.radius, this.sigma);

  final Offset center;
  final double radius;
  final double sigma;
}

/// The phone the artboards are drawn on. The pool centers keep their place as
/// a share of the width and height; radii and blur grow with the shortest
/// side, so a tablet gets larger pools in the same places.
const _referenceSize = Size(390, 844);

const _peach = _Pool(Offset(80, 80), 170, 50);
const _lilac = _Pool(Offset(340, 330), 180, 60);
const _sky = _Pool(Offset(50, 680), 160, 60);
const _butter = _Pool(Offset(320, 764), 150, 60);

/// How much of the light remains at a distance of `radius + k * sigma` from
/// the center of a blurred disc, for k = -2 to 3: the Gaussian edge of
/// `filter: blur`, as gradient stops.
const _edgeSteps = [-2.0, -1.0, 0.0, 1.0, 2.0, 3.0];
const _edgeLight = [0.977, 0.841, 0.5, 0.159, 0.023, 0.0];

typedef _Lights = ({Color peach, Color lilac, Color sky, Color butter});

_Lights _lights(BuildContext context) {
  final colors = context.appColors;
  return (
    peach: colors.airPeach,
    lilac: colors.airLilac,
    sky: colors.airSky,
    butter: colors.airButter,
  );
}

class _AirPainter extends CustomPainter {
  const new({required this.ground, required this.lights});

  final Color ground;
  final _Lights lights;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas
      ..clipRect(bounds)
      ..drawRect(bounds, Paint()..color = ground);

    final scale = size.shortestSide / _referenceSize.shortestSide;
    for (final (pool, color) in [
      (_peach, lights.peach),
      (_lilac, lights.lilac),
      (_sky, lights.sky),
      (_butter, lights.butter),
    ]) {
      _paintPool(canvas, size, scale, pool, color);
    }
  }

  void _paintPool(
    Canvas canvas,
    Size size,
    double scale,
    _Pool pool,
    Color color,
  ) {
    final center = Offset(
      pool.center.dx / _referenceSize.width * size.width,
      pool.center.dy / _referenceSize.height * size.height,
    );
    final radius = pool.radius * scale;
    final sigma = pool.sigma * scale;
    final reach = radius + _edgeSteps.last * sigma;

    final shader = RadialGradient(
      colors: [
        color,
        for (final light in _edgeLight) color.withValues(alpha: light),
      ],
      stops: [
        0,
        for (final step in _edgeSteps) (radius + step * sigma) / reach,
      ],
    ).createShader(Rect.fromCircle(center: center, radius: reach));

    canvas.drawCircle(center, reach, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_AirPainter oldDelegate) =>
      ground != oldDelegate.ground || lights != oldDelegate.lights;
}
