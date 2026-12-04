import 'package:compapp_design/src/foundation/glasshouse_palette.dart';
import 'package:compapp_design/src/foundation/glasshouse_plan.dart';
import 'package:compapp_design/src/foundation/glasshouse_scene.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_painter.dart';
import 'package:compapp_design/src/foundation/glasshouse_static_picture.dart';
import 'package:compapp_design/src/models/glasshouse_view.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:flutter/material.dart';

/// The home as a glass model, seen in isometric: the lead of the Dashboard.
///
/// The plan comes from the kinds and the order of the rooms of [view] (see
/// `GlasshouseView` for the order the app must keep). Each room is a floor
/// with the furniture of its kind, inside glass walls on a slab, as on the
/// Dashboard artboard; room names are left to the room chips.
///
/// This is the static layer: it is recorded once into a picture, rasterized
/// once into an image and drawn as that image, and recorded again only when
/// the plan, the size, the pixel ratio or the theme changes.
/// Who is in, the lights and what runs (Compapp-design#73), and selection,
/// the callout and the room chips (Compapp-design#74) come next; until then a
/// crowded home is drawn whole.
///
/// The house is decorative for assistive technology and excluded from
/// semantics: the room chips are its semantic twin. It takes the width it is
/// given and keeps the aspect ratio of the house; a home with no rooms draws
/// nothing.
class Glasshouse extends StatefulWidget {
  const new({required this.view, super.key});

  /// The rooms of the home, in creation order, and the selected one.
  final GlasshouseView view;

  @override
  State<Glasshouse> createState() => _GlasshouseState();
}

class _GlasshouseState extends State<Glasshouse> {
  late GlasshousePlan _plan = GlasshousePlan.pack(widget.view.rooms);
  late GlasshouseScene _scene = GlasshouseScene.of(_plan);
  GlasshouseStaticPicture? _static;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context);
    final palette = GlasshousePalette.of(theme.colorScheme, context.appColors);
    if (_static?.palette != palette) _record(palette);
  }

  @override
  void didUpdateWidget(Glasshouse oldWidget) {
    super.didUpdateWidget(oldWidget);
    final plan = GlasshousePlan.pack(widget.view.rooms);
    if (plan == _plan) return;
    _plan = plan;
    _scene = GlasshouseScene.of(plan);
    _record(_static!.palette);
  }

  /// Starts a new static picture for the current scene in [palette].
  void _record(GlasshousePalette palette) {
    _static?.dispose();
    _static = GlasshouseStaticPicture(scene: _scene, palette: palette);
  }

  @override
  void dispose() {
    _static?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_scene.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: _scene.aspectRatio,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: GlasshouseStaticPainter(
              _static!,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
          ),
        ),
      ),
    );
  }
}
