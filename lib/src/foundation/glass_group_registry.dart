import 'package:flutter/widgets.dart';

/// The glass surfaces of one screen: the backdrop they share and, in debug
/// builds, the budget they keep.
///
/// Every `GlassSurface` under one `AppGlassGroup` filters the same
/// [backdropKey], so Impeller reads the backdrop once and, since every
/// surface uses the same filter, blurs it once for all of them. Surfaces of
/// one group must not overlap: where two do, only one filter shows.
///
/// The budget of Glass is at most [maxSurfaces] surfaces per screen, and none
/// inside a scrolling list: a list repeats its rows, so it would stack a
/// backdrop filter per row. Debug builds fail when a fourth surface mounts in
/// one group. The list rule is not checked, because a group may sit inside a
/// scroll view itself; a row of a list is Clay.
class GlassGroupRegistry {
  /// At most three glass surfaces per screen.
  static const int maxSurfaces = 3;

  final BackdropKey backdropKey = BackdropKey();

  final Set<State> _surfaces = {};

  /// Adds [surface] and fails when the group then holds more than
  /// [maxSurfaces]. Call it inside an `assert`.
  bool debugAdd(State surface) {
    _surfaces.add(surface);
    if (_surfaces.length > maxSurfaces) {
      throw FlutterError.fromParts([
        ErrorSummary(
          'More than $maxSurfaces glass surfaces are mounted in one '
          'AppGlassGroup.',
        ),
        ErrorDescription(
          'This group holds ${_surfaces.length}. The budget of Glass is at '
          'most $maxSurfaces surfaces per screen, none inside a scrolling '
          'list: each one filters the backdrop, and stacked backdrop filters '
          'are the classic cause of jank.',
        ),
        ErrorHint(
          'Paint the other surfaces with Clay (AppClay), which has no blur.',
        ),
      ]);
    }
    return true;
  }

  /// Removes [surface]. Call it inside an `assert`.
  bool debugRemove(State surface) {
    _surfaces.remove(surface);
    return true;
  }
}

/// Hands the [GlassGroupRegistry] of the nearest `AppGlassGroup` to the glass
/// surfaces below it.
class GlassGroupScope extends InheritedWidget {
  const new({required this.registry, required super.child, super.key});

  final GlassGroupRegistry registry;

  static GlassGroupRegistry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassGroupScope>()?.registry;

  @override
  bool updateShouldNotify(GlassGroupScope oldWidget) =>
      registry != oldWidget.registry;
}
