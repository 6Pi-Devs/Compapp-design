import 'package:compapp_design/src/foundation/light_decoration.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// The outline of an [AppLight].
enum AppLightShape {
  /// A circle: a member orb.
  orb,

  /// A rounded box with the corner of a tile (`radius.tile`): the iris tile.
  tile,
}

/// A Light surface: people and running things emit colour. A radial highlight
/// from white to [color] under a 2 px white ring, glowing in [color] instead
/// of casting a neutral drop shadow. The same in both themes.
///
/// It takes the size of its [child], or of its parent's constraints when
/// there is none; an orb is the circle that fits that box. It is decorative
/// and adds no semantics; [child] keeps its own.
class AppLight extends StatelessWidget {
  const new({
    required this.color,
    this.shape = AppLightShape.orb,
    this.child,
    super.key,
  });

  /// The colour of the light, such as a member light from
  /// `AppColors.lightAt`. Ink (`AppColors.onLight`) keeps 4.5:1 on each
  /// member light.
  final Color color;

  final AppLightShape shape;

  /// What sits in the light, such as initials.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LightDecoration.of(
        color,
        brightness: Theme.of(context).brightness,
        borderRadius: switch (shape) {
          AppLightShape.orb => null,
          AppLightShape.tile => BorderRadius.circular(AppRadius.tile),
        },
      ),
      child: child ?? const SizedBox.expand(),
    );
  }
}
