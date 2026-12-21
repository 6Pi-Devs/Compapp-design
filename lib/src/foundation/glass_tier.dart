import 'dart:ui' as ui;

import 'package:compapp_design/src/foundation/glass_lens.dart';
import 'package:compapp_design/src/foundation/glass_tier_override.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Builds the `BackdropFilter` of a Glass surface over [child] with [filter],
/// shared with the `AppGlassGroup` above it when [grouped].
typedef GlassBackdropBuilder = Widget Function(
  BuildContext context,
  ui.ImageFilter filter,
  bool grouped,
  Widget child,
);

/// Chooses the backdrop filter of a Glass surface that is not Clay.
///
/// Tier 1 is [tier1], grouped, so the surfaces of an `AppGlassGroup` share one
/// backdrop read. Tier 2, where the engine can run a shader as an image filter
/// (Impeller) and the lens program has loaded, is the lens over [tier1] built
/// from the rect of this surface and not grouped, so each surface reads its own
/// backdrop and the lens bends its own edges. The rect is measured after each
/// frame while a lens can be used, so a surface is tier 1 until the first
/// measure and follows a move or a resize a frame late.
class GlassTierBuilder extends StatefulWidget {
  const new({
    required this.tier1,
    required this.builder,
    required this.child,
    super.key,
  });

  final ui.ImageFilter tier1;
  final GlassBackdropBuilder builder;
  final Widget child;

  @override
  State<GlassTierBuilder> createState() => _GlassTierBuilderState();
}

class _GlassTierBuilderState extends State<GlassTierBuilder> {
  Rect? _measured;

  void _measure(Rect rect) {
    if (!mounted || rect == _measured) return;
    setState(() => _measured = rect);
  }

  @override
  Widget build(BuildContext context) {
    final override = GlassTierOverride.maybeOf(context);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final measured = _measured;
    final pane = measured == null
        ? null
        : GlassLens.paneRect(measured.topLeft, measured.size, pixelRatio);

    if (override != null) {
      return _Backdrop(
        tier1: widget.tier1,
        builder: widget.builder,
        lens: override.supported ? override.tier2 : null,
        pane: pane,
        onMeasured: _measure,
        child: widget.child,
      );
    }
    if (!ui.ImageFilter.isShaderFilterSupported) {
      return _Backdrop(
        tier1: widget.tier1,
        builder: widget.builder,
        lens: null,
        pane: null,
        onMeasured: _measure,
        child: widget.child,
      );
    }
    return ValueListenableBuilder<ui.FragmentProgram?>(
      valueListenable: GlassLens.program,
      builder: (context, program, child) => _Backdrop(
        tier1: widget.tier1,
        builder: widget.builder,
        lens: program == null
            ? null
            : (pane) => GlassLens.filterOver(
                widget.tier1,
                program,
                pane: pane,
                pixelRatio: pixelRatio,
              ),
        pane: pane,
        onMeasured: _measure,
        child: child!,
      ),
      child: widget.child,
    );
  }
}

class _Backdrop extends StatelessWidget {
  const new({
    required this.tier1,
    required this.builder,
    required this.lens,
    required this.pane,
    required this.onMeasured,
    required this.child,
  });

  final ui.ImageFilter tier1;
  final GlassBackdropBuilder builder;
  final GlassLensFilter? lens;
  final Rect? pane;
  final ValueChanged<Rect> onMeasured;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lens = this.lens;
    final pane = this.pane;
    return _PaneProbe(
      onMeasured: lens == null ? null : onMeasured,
      child: lens == null || pane == null
          ? builder(context, tier1, true, child)
          : builder(context, lens(pane), false, child),
    );
  }
}

/// Reports the rect of its child in logical pixels, in the space of the view,
/// after each frame in which it is somewhere new, whether or not the frame
/// painted it: a transform above a repaint boundary moves it without a paint.
/// Silent while [onMeasured] is null.
class _PaneProbe extends SingleChildRenderObjectWidget {
  const new({required this.onMeasured, required super.child});

  final ValueChanged<Rect>? onMeasured;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPaneProbe(onMeasured);

  @override
  void updateRenderObject(BuildContext context, _RenderPaneProbe renderObject) {
    renderObject.onMeasured = onMeasured;
  }
}

class _RenderPaneProbe extends RenderProxyBox {
  new(this._onMeasured);

  ValueChanged<Rect>? _onMeasured;
  Rect? _reported;
  bool _watching = false;

  ValueChanged<Rect>? get onMeasured => _onMeasured;

  set onMeasured(ValueChanged<Rect>? value) {
    if (value == _onMeasured) return;
    _onMeasured = value;
    _reported = null;
    if (attached) _watch();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _watch();
  }

  void _watch() {
    if (_watching || _onMeasured == null) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback(_check);
  }

  void _check(Duration _) {
    _watching = false;
    final onMeasured = _onMeasured;
    if (!attached || onMeasured == null) return;
    if (hasSize) {
      final rect = MatrixUtils.transformRect(
        getTransformTo(null),
        Offset.zero & size,
      );
      if (rect != _reported) {
        _reported = rect;
        onMeasured(rect);
      }
    }
    _watch();
  }
}
