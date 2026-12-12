import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:compapp_design/src/foundation/air_pool.dart';
import 'package:flutter/rendering.dart';

/// The still Air ground: [ground] with the four [AirPool]s at rest, each a
/// radial gradient with a Gaussian edge, with no blur filter and no shader
/// program. It is the look under reduce motion and while the drifting shader
/// loads or when it cannot load.
class AirMeshPainter extends CustomPainter {
  const new({required this.ground, required this.lights});

  final Color ground;
  final AirLights lights;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas
      ..clipRect(bounds)
      ..drawRect(bounds, Paint()..color = ground);

    for (final (pool, color) in [
      for (var i = 0; i < AirPool.all.length; i++)
        (AirPool.all[i], lights.all[i]),
    ]) {
      _paintPool(canvas, pool.placeIn(size), color);
    }
  }

  void _paintPool(Canvas canvas, AirPoolPlacement pool, Color color) {
    final (:center, :radius, :sigma) = pool;
    final reach = radius + AirPool.edgeSteps.last * sigma;

    final shader = RadialGradient(
      colors: [
        color,
        for (final light in AirPool.edgeLight) color.withValues(alpha: light),
      ],
      stops: [
        0,
        for (final step in AirPool.edgeSteps) (radius + step * sigma) / reach,
      ],
    ).createShader(Rect.fromCircle(center: center, radius: reach));

    canvas.drawCircle(center, reach, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(AirMeshPainter oldDelegate) =>
      ground != oldDelegate.ground || lights != oldDelegate.lights;
}
