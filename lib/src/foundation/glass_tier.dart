import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glass_lens.dart';
import 'package:compapp_design/src/foundation/glass_tier_override.dart';
import 'package:flutter/widgets.dart';

/// Chooses the backdrop filter of a Glass surface that is not Clay: the lens
/// over [tier1] (tier 2) where the engine can run a shader as an image filter
/// (Impeller) and the lens program has loaded, else [tier1].
///
/// [builder] gets the chosen filter and [child] untouched, so the loading of
/// the lens rebuilds only what [builder] returns.
class GlassTierBuilder extends StatelessWidget {
  const new({
    required this.tier1,
    required this.builder,
    this.child,
    super.key,
  });

  final ui.ImageFilter tier1;
  final ValueWidgetBuilder<ui.ImageFilter> builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final override = GlassTierOverride.maybeOf(context);
    if (override != null) {
      final tier2 = override.supported ? override.tier2 : null;
      return builder(context, tier2 ?? tier1, child);
    }
    if (!ui.ImageFilter.isShaderFilterSupported) {
      return builder(context, tier1, child);
    }
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return ValueListenableBuilder<ui.FragmentProgram?>(
      valueListenable: GlassLens.program,
      builder: (context, program, child) => builder(
        context,
        program == null
            ? tier1
            : GlassLens.filterOver(tier1, program, pixelRatio: pixelRatio),
        child,
      ),
      child: child,
    );
  }
}
