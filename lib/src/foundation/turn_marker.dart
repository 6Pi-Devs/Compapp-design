import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The mark of a cleaning turn: a small ink square, sharp where the dots of
/// events are round, edged in clay so it shows on a filled disc.
class TurnMarker extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: AppSizes.calendarMarker,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.onSurface,
          borderRadius: AppRadius.pebble(AppSizes.calendarMarker),
          border: Border.all(color: scheme.surfaceContainerLowest),
        ),
      ),
    );
  }
}
