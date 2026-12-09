import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:compapp_design/src/foundation/house_outline_painter.dart';
import 'package:compapp_design/src/foundation/wireframe_house.dart';
import 'package:compapp_design/src/tokens/app_colors_context.dart';
import 'package:compapp_design/src/tokens/app_decor.dart';
import 'package:compapp_design/src/tokens/app_motion.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The loading state of a full screen: the house drawn as an isometric
/// wireframe, with marching dashes (`motion.loading-dash`) and a scan band
/// that sweeps the floor (`motion.loading-scan`, alternating), over a short
/// [label] such as "Loading your home…". It replaces a centred spinner;
/// skeletons (`AppSkeleton`) mirror the rest of the screen around it.
///
/// It is one live region named by [label], so a screen reader announces the
/// loading once; the drawing is excluded from semantics.
///
/// Under reduce motion the outline is static and there is no band, and no
/// ticker runs. Its tickers follow [TickerMode], so a loader off screen does
/// not tick. Only the outline repaints while it moves (`RepaintBoundary`); the
/// glow under the house is drawn once.
///
/// The house is `size.house-loader-width` wide and shrinks to fit a narrower
/// column; the label grows with the text scale.
class AppHouseLoader extends StatefulWidget {
  const new({required this.label, super.key});

  /// What is loading, such as "Loading your home…". It is shown under the
  /// house and announced.
  final String label;

  @override
  State<AppHouseLoader> createState() => _AppHouseLoaderState();
}

class _AppHouseLoaderState extends State<AppHouseLoader>
    with TickerProviderStateMixin {
  static const WireframeHouse _house = WireframeHouse.preset;

  AnimationController? _march;
  AnimationController? _scan;
  CurvedAnimation? _scanCurve;

  /// What the painter reads: the running loops, or 0 under reduce motion.
  final ProxyAnimation _marchPhase = ProxyAnimation(kAlwaysDismissedAnimation);
  final ProxyAnimation _scanPhase = ProxyAnimation(kAlwaysDismissedAnimation);
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AccessibilityPreferences.reduceMotionOf(context);
    _reduced ? _stop() : _run();
  }

  /// Starts the dashes and the band, once.
  void _run() {
    if (_march != null) return;
    final march = _march = AnimationController(
      vsync: this,
      duration: AppMotion.loadingDash,
    )..repeat();
    final scan = _scan = AnimationController(
      vsync: this,
      duration: AppMotion.loadingScan,
    )..repeat(reverse: true);
    final curve = _scanCurve = CurvedAnimation(
      parent: scan,
      curve: AppMotion.loadingScanCurve,
    );
    _marchPhase.parent = march;
    _scanPhase.parent = curve;
  }

  /// Rests the outline and disposes of the tickers.
  void _stop() {
    _marchPhase.parent = kAlwaysDismissedAnimation;
    _scanPhase.parent = kAlwaysDismissedAnimation;
    _dispose();
  }

  void _dispose() {
    _scanCurve?.dispose();
    _scan?.dispose();
    _march?.dispose();
    _scanCurve = null;
    _scan = null;
    _march = null;
  }

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    const width = AppSizes.houseLoaderWidth;
    final size = Size(width, width / _house.aspectRatio);
    return Semantics(
      container: true,
      liveRegion: true,
      label: widget.label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox.fromSize(
                size: size,
                child: CustomPaint(
                  painter: _HouseShadowPainter(
                    house: _house,
                    color: colors.irisDeep.withValues(
                      alpha: colors.irisDeep.a * AppDecor.houseShadow,
                    ),
                  ),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: HouseOutlinePainter(
                        house: _house,
                        march: _marchPhase,
                        scan: _reduced ? null : _scanPhase,
                        strokeColor: scheme.primary,
                        faceColor: scheme.surface.withValues(
                          alpha: scheme.surface.a * AppDecor.wireFace,
                        ),
                        floorColor: scheme.surface.withValues(
                          alpha: scheme.surface.a * AppDecor.wireFloor,
                        ),
                        scanColor: scheme.primary.withValues(
                          alpha: scheme.primary.a * AppDecor.scanBand,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: AppTypography.loaderLabel.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The glow under the house: an oval blurred by `size.house-shadow-blur`.
/// It never moves, so it sits outside the boundary that repaints.
class _HouseShadowPainter extends CustomPainter {
  const new({required this.house, required this.color});

  final WireframeHouse house;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final projection = house.projectionFor(
      size,
      margin: AppSizes.wireStroke / 2,
    );
    final oval = Rect.fromLTRB(
      projection.origin.dx + house.shadow.left * projection.scale,
      projection.origin.dy + house.shadow.top * projection.scale,
      projection.origin.dx + house.shadow.right * projection.scale,
      projection.origin.dy + house.shadow.bottom * projection.scale,
    );
    canvas.drawOval(
      oval,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          AppSizes.houseShadowBlur * projection.scale,
        ),
    );
  }

  @override
  bool shouldRepaint(_HouseShadowPainter oldDelegate) =>
      oldDelegate.house != house || oldDelegate.color != color;
}
