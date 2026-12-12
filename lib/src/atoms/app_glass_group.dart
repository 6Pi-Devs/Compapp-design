import 'package:compapp_design/src/foundation/glass_group_registry.dart';
import 'package:flutter/widgets.dart';

/// Placed once per screen, above its glass surfaces (`AppGlass` and the
/// components painted with Glass), so they share one backdrop read on tier 1:
/// on Impeller the backdrop is read once and, since every surface uses the same
/// filter, blurred once for all of them. On Skia each surface still filters
/// its own backdrop, and so does each tier 2 surface, whose lens is built from
/// its own rect and so is not shared.
///
/// The budget of Glass is at most three surfaces per screen and none inside a
/// scrolling list. Debug builds fail when a fourth visible surface mounts in
/// one group; a surface under a disabled `TickerMode` (a tab an indexed stack
/// keeps mounted and hides) is not counted. The list rule is not checked: a
/// row of a list is Clay. On tier 1 the surfaces of a group must not overlap,
/// or only one filter shows where they do.
///
/// It draws nothing and adds no semantics.
class AppGlassGroup extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<AppGlassGroup> createState() => _AppGlassGroupState();
}

class _AppGlassGroupState extends State<AppGlassGroup> {
  final _registry = GlassGroupRegistry();

  @override
  Widget build(BuildContext context) => BackdropGroup(
    backdropKey: _registry.backdropKey,
    child: GlassGroupScope(registry: _registry, child: widget.child),
  );
}
