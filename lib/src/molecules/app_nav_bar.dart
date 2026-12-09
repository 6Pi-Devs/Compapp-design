import 'dart:async';
import 'dart:math' as math;

import 'package:compapp_design/src/atoms/app_badge.dart';
import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/foundation/glass_surface.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/foundation/spring_motion.dart';
import 'package:compapp_design/src/models/nav_destination_view.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The bar at the bottom of the main screens: a floating Glass bar with one
/// tab per destination.
///
/// The bar knows nothing about routes. The app passes the [destinations], the
/// [selectedIndex] and [onSelected], which is called with the index of the
/// tapped destination, also when it is the selected one (the app may scroll to
/// the top). Every string is a prop.
///
/// The bar is Glass (`radius.pill`, `size.nav-inset` around the tabs) and
/// floats 16 above the bottom of the screen and 16 from its sides, so the page
/// shows around it. Inactive tabs are the icon over a 12 px label in
/// ink-muted; the selected one is an iris pill with the nav-active glow, wider
/// than the others ([activeFlex]), its icon and 14 px label side by side in
/// on-iris. When the selection changes the pill slides and widens under the
/// new tab on `spring.glide`, the only shape morph of the system, and the
/// colour of each tab follows the pill; with reduce motion the pill jumps.
/// Under reduce transparency or high contrast the bar is Clay. Selection never
/// relies on colour alone: the pill is a shape and the selected tab lays its
/// label beside its icon.
///
/// A [NavDestinationView.badgeCount] above zero draws a count badge at the top
/// end of the icon, never over it. The badge is only a visual copy: the
/// destination reads its `semanticLabel` ("Calendar, 2 new events") once, as
/// one button.
///
/// For assistive technology the bar is a navigation landmark named by
/// [semanticLabel]. Each destination is a focusable button with a selected
/// state, in a mutually exclusive group, named by its label. Tabs are
/// `size.nav-tab` (56) tall and at least 48 wide; a tab is never narrower than
/// its longest word, and the others give way. The order mirrors in
/// right-to-left text.
///
/// The bar holds at most [maxDestinations] destinations, like the board: with
/// more, a label like "Calendario" no longer fits a tab of a 360 wide phone.
/// Keep labels to short single words. 360 is the narrowest width the bar
/// supports, the smallest target of the app.
///
/// The bar takes the bottom inset of the screen (the home indicator) as its
/// bottom margin when it is larger than 16, so it needs no `SafeArea` below
/// it. It floats: a page that scrolls behind it gives its content a bottom
/// padding of the height of the bar (`AppHomeShell` does).
///
/// The one place where this design system caps the text scale: the labels and
/// the badge counts of this bar stop growing at [maxLabelTextScale] (1.3), as
/// the labels of Material's `NavigationBar` do (`_kMaxLabelTextScaleFactor`,
/// whose docs say a bottom bar loses its usability at larger sizes). Four
/// tabs of a phone cannot hold a word at 2.0 without cutting it. The full
/// label stays in the semantics, and assistive technology is not capped.
///
/// The bar is one Glass surface, so it counts towards the three of a screen
/// under the screen's `AppGlassGroup`.
class AppNavBar extends StatefulWidget {
  const new({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
  }) : assert(destinations.length > 0, 'The bar needs a destination'),
       assert(
         destinations.length <= maxDestinations,
         'The bar holds at most $maxDestinations destinations',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < destinations.length,
         'selectedIndex is outside the destinations',
       );

  /// The most destinations the bar holds.
  static const int maxDestinations = 4;

  /// The text scale where labels and badge counts stop growing.
  static const double maxLabelTextScale = 1.3;

  /// How much wider the selected tab is than the others, as on the
  /// artboards.
  static const double activeFlex = 1.7;

  final List<NavDestinationView> destinations;

  /// Index of the selected destination.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Name of the navigation landmark, for example "Main".
  final String semanticLabel;

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar>
    with SingleTickerProviderStateMixin {
  /// Where the pill is, as a tab index. Unbounded, so the spring overshoots
  /// the tab it goes to.
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(AppNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex) return;
    unawaited(
      SpringMotion.animateTo(
        context,
        _position,
        widget.selectedIndex.toDouble(),
        spring: AppMotion.glideSpring,
      ),
    );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final destinations = widget.destinations;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: widget.semanticLabel,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          math.max(AppSpacing.md, inset),
        ),
        child: GlassSurface(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.navInset),
            child: AnimatedBuilder(
              animation: _position,
              builder: (context, _) {
                final position = _position.value.clamp(
                  0.0,
                  destinations.length - 1.0,
                );
                return _NavTrack(
                  position: position,
                  pill: scheme.primary,
                  textDirection: Directionality.of(context),
                  children: [
                    for (final (index, destination) in destinations.indexed)
                      _Destination(
                        key: ValueKey(destination.id),
                        destination: destination,
                        selected: index == widget.selectedIndex,
                        onPill: (1 - (position - index).abs()).clamp(0.0, 1.0),
                        onTap: () => widget.onSelected(index),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const new({
    required this.destination,
    required this.selected,
    required this.onPill,
    required this.onTap,
    super.key,
  });

  /// The gap between an icon and the label under it, as on the artboards.
  static const double _labelGap = AppSpacing.xs / 2;

  final NavDestinationView destination;
  final bool selected;

  /// How much of the pill lies under this tab, from 0 to 1: the colour of its
  /// content follows the pill while it slides.
  final double onPill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = Color.lerp(
      scheme.onSurfaceVariant,
      scheme.onPrimary,
      onPill,
    )!;
    final spoken = destination.semanticLabel;
    final label = MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppNavBar.maxLabelTextScale,
      child: Text(
        destination.label,
        textAlign: TextAlign.center,
        style: (selected ? AppTypography.labelSm : AppTypography.navLabel)
            .copyWith(color: color),
      ),
    );

    return PressFeedback(
      child: TextButton(
        key: Key('nav.${destination.id}'),
        onPressed: onTap,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTarget, AppSizes.navTab),
          ),
          // An inactive tab is centred while its label takes one line, and
          // its icon stays on the line of the others when a label wraps. The
          // pill keeps its content further off its round ends.
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: selected ? AppSpacing.sm : AppSpacing.xs,
              vertical: selected ? AppSpacing.xs : AppSpacing.sm,
            ),
          ),
          alignment: selected ? Alignment.center : Alignment.topCenter,
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          foregroundColor: WidgetStatePropertyAll(color),
        ),
        child: Semantics(
          label: spoken == null || spoken.isEmpty ? destination.label : spoken,
          selected: selected,
          inMutuallyExclusiveGroup: true,
          excludeSemantics: true,
          child: selected
              // The label goes beside the icon, or under it when the two do
              // not fit the tab side by side.
              ? Wrap(
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: _labelGap,
                  children: [
                    _Glyph(destination: destination, color: color),
                    label,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Glyph(destination: destination, color: color),
                    const SizedBox(height: _labelGap),
                    label,
                  ],
                ),
        ),
      ),
    );
  }
}

/// The icon of a destination and its count badge, beside the icon at its top
/// end, never over it. The badge is in the flow, so the tab makes room for it
/// and a label beside the icon starts after it; in a tab too narrow for both
/// it goes under the icon.
class _Glyph extends StatelessWidget {
  const new({required this.destination, required this.color});

  final NavDestinationView destination;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = AppIcon(
      destination.icon,
      size: AppSizes.glyphNav,
      color: color,
    );
    final count = destination.badgeCount;
    if (count == 0) return icon;

    // As wide as the icon and the badge side by side, so the least width of
    // the tab holds both.
    return IntrinsicWidth(
      child: Wrap(
        children: [
          icon,
          ExcludeSemantics(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppNavBar.maxLabelTextScale,
              child: AppBadge.count(count),
            ),
          ),
        ],
      ),
    );
  }
}

/// The tabs side by side, `AppSpacing.xs` apart, with the pill painted under
/// them.
///
/// [position] is where the pill is, as a tab index: a fraction lies between
/// two tabs. Each tab weighs 1, plus `activeFlex - 1` times how much of the
/// pill lies under it, so the selected tab is [AppNavBar.activeFlex] wide and
/// the extra weight passes from one tab to the next while the pill slides. A
/// tab never gets less than its longest word (its least intrinsic width) or
/// 48; the others share what is left by weight. All tabs take the height of
/// the tallest. The pill fills the rectangle between the two tabs it lies
/// under.
class _NavTrack extends MultiChildRenderObjectWidget {
  const new({
    required this.position,
    required this.pill,
    required this.textDirection,
    required super.children,
  });

  final double position;
  final Color pill;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNavTrack(
    position: position,
    pill: pill,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderNavTrack renderObject,
  ) {
    renderObject
      ..position = position
      ..pill = pill
      ..textDirection = textDirection;
  }
}

class _TrackParentData extends ContainerBoxParentData<RenderBox>;

class _RenderNavTrack extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TrackParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TrackParentData> {
  new({
    required this._position,
    required this._pill,
    required this._textDirection,
  });

  static const double _spacing = AppSpacing.xs;

  double _position;
  double get position => _position;
  set position(double value) {
    if (value == _position) return;
    _position = value;
    markNeedsLayout();
  }

  Color _pill;
  Color get pill => _pill;
  set pill(Color value) {
    if (value == _pill) return;
    _pill = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TrackParentData) {
      child.parentData = _TrackParentData();
    }
  }

  double _gaps(int count) => _spacing * math.max(0, count - 1);

  double _leastWidth(RenderBox tab) =>
      math.max(AppSizes.minTarget, tab.getMinIntrinsicWidth(double.infinity));

  /// The width of each tab in [width]: by weight, but never under its least
  /// width. When even the least widths do not fit (a screen under 360, or
  /// long labels with four 99+ badges at 1.3), every tab keeps 48 and they
  /// share the rest in proportion to what they lack: a label breaks or a
  /// badge goes under its icon, but nothing leaves the bar.
  List<double> _widths(double width) {
    final tabs = getChildrenAsList();
    final available = math.max<double>(0, width - _gaps(tabs.length));
    final least = [for (final tab in tabs) _leastWidth(tab)];
    final leastSum = least.fold<double>(0, (sum, w) => sum + w);
    if (leastSum >= available) {
      const floor = AppSizes.minTarget;
      final extra = leastSum - floor * tabs.length;
      final room = math.max<double>(0, available - floor * tabs.length);
      final share = extra == 0 ? 0.0 : room / extra;
      return [for (final w in least) floor + (w - floor) * share];
    }
    final weights = [
      for (var i = 0; i < tabs.length; i++)
        1 +
            (AppNavBar.activeFlex - 1) *
                (1 - (_position - i).abs()).clamp(0.0, 1.0),
    ];
    final fixed = List.filled(tabs.length, false);
    final widths = List<double>.filled(tabs.length, 0);
    var changed = true;
    while (changed) {
      changed = false;
      var room = available;
      var weight = 0.0;
      for (var i = 0; i < tabs.length; i++) {
        if (fixed[i]) {
          room -= least[i];
        } else {
          weight += weights[i];
        }
      }
      for (var i = 0; i < tabs.length; i++) {
        if (fixed[i]) {
          widths[i] = least[i];
          continue;
        }
        widths[i] = room * weights[i] / weight;
        if (widths[i] < least[i]) {
          fixed[i] = true;
          changed = true;
        }
      }
    }
    return widths;
  }

  double _width(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : constraints.constrainWidth(getMaxIntrinsicWidth(double.infinity));

  double _height(List<double> widths) {
    var height = 0.0;
    for (final (i, tab) in getChildrenAsList().indexed) {
      height = math.max(height, tab.getMaxIntrinsicHeight(widths[i]));
    }
    return height;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final tabs = getChildrenAsList();
    return tabs.fold<double>(0, (sum, tab) => sum + _leastWidth(tab)) +
        _gaps(tabs.length);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final tabs = getChildrenAsList();
    return tabs.fold<double>(
          0,
          (sum, tab) =>
              sum +
              math.max(
                AppSizes.minTarget,
                tab.getMaxIntrinsicWidth(double.infinity),
              ),
        ) +
        _gaps(tabs.length);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height(_widths(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(_widths(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _width(constraints);
    return constraints.constrain(Size(width, _height(_widths(width))));
  }

  @override
  void performLayout() {
    final width = _width(constraints);
    final widths = _widths(width);
    final height = constraints.constrainHeight(_height(widths));
    final rtl = textDirection == TextDirection.rtl;
    var x = rtl ? width : 0.0;
    for (final (i, tab) in getChildrenAsList().indexed) {
      tab.layout(BoxConstraints.tight(Size(widths[i], height)));
      final data = tab.parentData! as _TrackParentData;
      if (rtl) {
        x -= widths[i];
        data.offset = Offset(x, 0);
        x -= _spacing;
      } else {
        data.offset = Offset(x, 0);
        x += widths[i] + _spacing;
      }
    }
    size = constraints.constrain(Size(width, height));
  }

  Rect _rectOf(RenderBox tab) =>
      (tab.parentData! as _TrackParentData).offset & tab.size;

  @override
  void paint(PaintingContext context, Offset offset) {
    final tabs = getChildrenAsList();
    if (tabs.isNotEmpty) _paintPill(context.canvas, offset, tabs);
    defaultPaint(context, offset);
  }

  /// The iris pill with the glow and the inner highlight of
  /// `elevation.nav-active`.
  void _paintPill(Canvas canvas, Offset offset, List<RenderBox> tabs) {
    final from = _position.floor().clamp(0, tabs.length - 1);
    final to = _position.ceil().clamp(0, tabs.length - 1);
    final rect = Rect.lerp(
      _rectOf(tabs[from]),
      _rectOf(tabs[to]),
      _position - from,
    )!.shift(offset);
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(rect.shortestSide / 2),
    );

    for (final glow in AppShadows.navActive) {
      canvas.drawRRect(
        shape.shift(glow.offset).inflate(glow.spreadRadius),
        glow.toPaint(),
      );
    }
    canvas
      ..drawRRect(shape, Paint()..color = pill)
      ..save()
      ..clipRRect(shape);
    for (final highlight in AppShadows.navActiveInset) {
      // An inset shadow lights the band of the shape that its copy, moved by
      // the offset, leaves uncovered.
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(highlight.offset.distance))
          ..addRRect(shape.shift(highlight.offset)),
        highlight.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
