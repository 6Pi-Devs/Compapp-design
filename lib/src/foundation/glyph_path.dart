import 'dart:ui' show Path;

import 'package:compapp_design/src/models/app_icons.dart';
import 'package:path_parsing/path_parsing.dart';

/// The [Path] of a glyph of the [AppIcons] set, in the units of its grid
/// (`AppIcons.gridSize`), parsed once per glyph.
///
/// `AppIcon` draws it as a widget; a painter that puts a glyph inside a
/// drawing (the beacons of the Glasshouse) draws the same path.
abstract final class GlyphPath {
  static final Map<AppIcons, Path> _paths = {};

  /// The path of [icon], stroked with `AppIcons.strokeWidth`, round caps and
  /// round joins.
  static Path of(AppIcons icon) => _paths.putIfAbsent(icon, () {
    final builder = _PathBuilder();
    writeSvgPathDataToPath(icon.pathData, builder);
    return builder.path;
  });
}

class _PathBuilder implements PathProxy {
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}
