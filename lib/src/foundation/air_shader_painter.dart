import 'dart:ui' show FragmentShader;

import 'package:compapp_design/src/foundation/air_lights.dart';
import 'package:compapp_design/src/foundation/air_pool.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// The drifting Air ground: one full-screen draw of `shaders/air.frag`, with
/// the [AirPool]s placed at the time of [time]. It repaints when [time]
/// changes and holds no clock.
class AirShaderPainter extends CustomPainter {
  new({
    required this.shader,
    required this.time,
    required this.ground,
    required this.lights,
  }) : super(repaint: time);

  final FragmentShader shader;
  final ValueListenable<Duration> time;
  final Color ground;
  final AirLights lights;

  /// The most the grain leans a pixel towards [ground]. Towards the ground
  /// only, so the grain never takes a light below the contrast of ink.
  static const grain = 0.04;

  @override
  void paint(Canvas canvas, Size size) {
    var index = 0;
    void put(double value) => shader.setFloat(index++, value);
    void putColor(Color color) => [color.r, color.g, color.b, 1.0].forEach(put);

    putColor(ground);
    for (final pool in AirPool.all) {
      final (:center, :radius, :sigma) = pool.placeIn(size, time.value);
      [center.dx, center.dy, radius, sigma].forEach(put);
    }
    lights.all.forEach(putColor);
    put(grain);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(AirShaderPainter oldDelegate) =>
      shader != oldDelegate.shader ||
      time != oldDelegate.time ||
      ground != oldDelegate.ground ||
      lights != oldDelegate.lights;
}
