import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:flutter/widgets.dart';

/// The corner of an [AppGlass].
enum AppGlassShape {
  /// A floating control: the nav bar, the presence switch (`radius.pill`).
  pill(AppRadius.pill),

  /// A callout (`radius.tile`, 32).
  tile(AppRadius.tile),

  /// A sheet (`radius.sheet`, 36).
  sheet(AppRadius.sheet);

  new(this.radius);

  final double radius;
}

/// A Glass surface, the material of what floats over the page: the nav bar,
/// callouts, the presence switch and sheets. The page behind shows through,
/// blurred, saturated and lit white; the edge is bright and the shadow soft
/// violet.
///
/// Glass is never for rows, cards or anything read in a list: that is
/// `AppClay`. A screen shows at most three glass surfaces and puts them under
/// one `AppGlassGroup`, so they share one backdrop read; debug builds fail on
/// a fourth in one group. Ink and ink-muted text keep 4.5:1 on Glass over
/// every Air light, but never put body text over busy content.
///
/// With reduce transparency or high contrast it is Clay: opaque, with a
/// hairline and no blur.
///
/// It takes the size of its [child], clips it to its corners and is a
/// transparent `Material`, so the ink of a button inside shows on it. It adds
/// no semantics; [child] keeps its own.
class AppGlass extends StatelessWidget {
  const new({required this.child, this.shape = AppGlassShape.tile, super.key});

  final Widget child;

  final AppGlassShape shape;

  @override
  Widget build(BuildContext context) => GlassSurface(
    borderRadius: BorderRadius.circular(shape.radius),
    child: child,
  );
}
