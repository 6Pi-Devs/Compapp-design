import 'package:compapp_design/src/foundation/furniture_kind.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the static layer of the Glasshouse, all derived from the
/// theme, so the night theme follows without colours of its own.
///
/// One light falls from the front right: the top of a box is its own colour,
/// its side face that colour under iris at `decor.house-side` and its front
/// face under iris at `decor.house-front`, a lilac shade as on the Dashboard
/// artboard instead of a grey one. Every face and floor has a white edge,
/// the white of glass at `decor.house-edge`, in both themes.
@immutable
class GlasshousePalette {
  const new({
    required this.glow,
    required this.slab,
    required this.structure,
    required this.floor,
    required this.runner,
    required this.edge,
    required this.wallTop,
    required this.wallBottom,
    required this.window,
    required this.sky,
    required this.shade,
    required this.furniture,
  });

  /// The palette of the theme of [scheme] and [colors].
  factory of(ColorScheme scheme, AppColors colors) {
    Color share(Color color, double share) =>
        color.withValues(alpha: color.a * share);
    return GlasshousePalette(
      glow: share(colors.irisDeep, AppDecor.houseGlow),
      slab: share(scheme.surface, AppDecor.houseSlab),
      structure: scheme.surface,
      floor: share(scheme.surface, AppDecor.houseFloor),
      runner: scheme.surfaceContainer,
      edge: colors.glass.withValues(alpha: AppDecor.houseEdge),
      wallTop: share(scheme.surface, AppDecor.houseWallTop),
      wallBottom: share(colors.airLilac, AppDecor.houseWallBottom),
      window: share(scheme.onSurface, AppDecor.houseWindow),
      sky: share(colors.airSky, AppDecor.houseSky),
      shade: scheme.primary,
      furniture: {
        FurnitureKind.bed: scheme.primaryContainer,
        FurnitureKind.pillow: scheme.surface,
        FurnitureKind.bathtub: colors.airSky,
        FurnitureKind.sink: scheme.surface,
        FurnitureKind.fridge: scheme.surface,
        FurnitureKind.counter: scheme.primaryContainer,
        FurnitureKind.stove: scheme.surfaceContainer,
        FurnitureKind.table: colors.airButter,
        FurnitureKind.sofa: colors.airLilac,
        FurnitureKind.sofaBack: colors.airLilac,
        FurnitureKind.rug: scheme.primaryContainer,
        FurnitureKind.plant: colors.mint,
        FurnitureKind.shelf: colors.airPeach,
      },
    );
  }

  /// The glow under the house, at its centre.
  final Color glow;

  /// The top of the slab the house stands on.
  final Color slab;

  /// The top of the slab's faces, the walls, the partitions and the curbs.
  final Color structure;

  /// The floor of a room and of the hall.
  final Color floor;

  /// The runner rug along the hall.
  final Color runner;

  /// The edge of every face and floor.
  final Color edge;

  /// The gradient of the inner face of a glass wall, from its top to its
  /// foot.
  final Color wallTop;
  final Color wallBottom;

  /// The pane of an unlit bedroom window, on the back wall.
  final Color window;

  /// The pane of a window of a common room, on the left wall.
  final Color sky;

  /// The colour the faces are shaded with.
  final Color shade;

  /// The top of each kind of furniture.
  final Map<FurnitureKind, Color> furniture;

  /// The front face of a box whose top is [top].
  Color front(Color top) =>
      Color.alphaBlend(shade.withValues(alpha: AppDecor.houseFront), top);

  /// The side face of a box whose top is [top].
  Color side(Color top) =>
      Color.alphaBlend(shade.withValues(alpha: AppDecor.houseSide), top);

  @override
  bool operator ==(Object other) =>
      other is GlasshousePalette &&
      other.glow == glow &&
      other.slab == slab &&
      other.structure == structure &&
      other.floor == floor &&
      other.runner == runner &&
      other.edge == edge &&
      other.wallTop == wallTop &&
      other.wallBottom == wallBottom &&
      other.window == window &&
      other.sky == sky &&
      other.shade == shade &&
      mapEquals(other.furniture, furniture);

  @override
  int get hashCode => Object.hash(
    glow,
    slab,
    structure,
    floor,
    runner,
    edge,
    wallTop,
    wallBottom,
    window,
    sky,
    shade,
    Object.hashAll(furniture.entries.map((e) => Object.hash(e.key, e.value))),
  );
}
