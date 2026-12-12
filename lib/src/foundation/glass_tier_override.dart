import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// The tier 2 filter of the pane at [pane], a rect in device pixels.
typedef GlassLensFilter = ui.ImageFilter Function(ui.Rect pane);

/// Replaces what the tier of Glass reads from the engine, for tests: whether
/// the shader filter is [supported] and, once the lens has loaded, the
/// [tier2] filter each surface below builds for its own pane. A null [tier2]
/// is a lens that is still loading. Not exported: nothing but tests puts it in
/// a tree.
class GlassTierOverride extends InheritedWidget {
  const new({
    required this.supported,
    required super.child,
    this.tier2,
    super.key,
  });

  final bool supported;
  final GlassLensFilter? tier2;

  static GlassTierOverride? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassTierOverride>();

  @override
  bool updateShouldNotify(GlassTierOverride oldWidget) =>
      supported != oldWidget.supported || tier2 != oldWidget.tier2;
}
