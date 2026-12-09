import 'package:compapp_design/compapp_design.dart';
import 'package:material_ui/material_ui.dart';

/// The four lights of the Air mesh side by side, in the colours of the
/// current theme, behind [child], which spans them with [padding] around
/// it. A Glass surface over it shows each light, and its blur shows at every
/// edge between two.
///
/// Golden scenarios are captured on their own, so a backdrop filter only has
/// what the use case itself paints behind it to filter.
class AirLightsBackdrop extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    super.key,
  });

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Stack(
      children: [
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final light in [
                colors.airPeach,
                colors.airLilac,
                colors.airSky,
                colors.airButter,
              ])
                Expanded(child: ColoredBox(color: light)),
            ],
          ),
        ),
        Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ],
    );
  }
}
