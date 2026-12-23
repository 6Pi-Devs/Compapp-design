import 'package:compapp_design/src/atoms/app_icon.dart';
import 'package:compapp_design/src/atoms/app_pebble.dart';
import 'package:compapp_design/src/atoms/app_status_dot.dart';
import 'package:compapp_design/src/foundation/clay_decoration.dart';
import 'package:compapp_design/src/foundation/press_feedback.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/models/member_view.dart';
import 'package:compapp_design/src/models/room_view.dart';
import 'package:compapp_design/src/tokens/app_radius.dart';
import 'package:compapp_design/src/tokens/app_shadows.dart';
import 'package:compapp_design/src/tokens/app_sizes.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A room as a chip: a pill with its [icon], its name and who is in it, the
/// [occupant]'s orb. With no [occupant] it shows the [takenLabel] ("In use")
/// when the room is taken, or the [freeLabel] ("free") beside a mint dot when
/// it is not. It is how a screen reader, a small screen or a large text size
/// reaches a room of the home: the semantic twin of a room of the Glasshouse
/// house (Compapp-design#74), so the app keeps both in sync through
/// [selected].
///
/// The pill is Clay, and [selected] turns it iris with white content and the
/// iris glow of an active control. Free is said in words, never by the mint
/// dot alone, and selection is exposed as selected, not only drawn.
///
/// It is one button named by [semanticLabel], which says the whole state
/// ("Kitchen, free. Tap to use it.", "Bathroom, in use by Marta, 12 min") and
/// replaces the visible texts and the orb for assistive technology. It takes
/// focus, Enter and Space activate it, and a press scales it and springs it
/// back. A null [onTap] disables it. It is at least `AppSizes.minTarget` (48)
/// tall, as wide as its content, and grows with large text: the name wraps,
/// the orb keeps its size. It mirrors in right-to-left.
class RoomChip extends StatelessWidget {
  const new({
    required this.room,
    required this.freeLabel,
    required this.semanticLabel,
    required this.onTap,
    this.occupant,
    this.takenLabel,
    this.icon,
    this.selected = false,
    super.key,
  }) : assert(semanticLabel != '', 'The chip needs a spoken label');

  final RoomView room;

  /// Who is in the room now, drawn as their orb. Null when nobody is drawn.
  final MemberView? occupant;

  /// The word shown when the room is taken but has no [occupant] to draw
  /// ("In use"). Null when the room is free.
  final String? takenLabel;

  /// The word shown when nobody is in the room ("free").
  final String freeLabel;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// The glyph of the room before its name, or none.
  final AppIcons? icon;

  /// Whether the room is the one selected in the house.
  final bool selected;

  static const _shape = StadiumBorder();
  static const _radius = BorderRadius.all(Radius.circular(AppRadius.pill));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = selected ? scheme.onPrimary : scheme.onSurface;
    final muted = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final occupant = this.occupant;
    final takenLabel = this.takenLabel;
    final icon = this.icon;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        if (icon != null) AppIcon(icon, size: AppSizes.glyphLg, color: ink),
        Flexible(
          child: Text(
            room.name,
            style: AppTypography.labelSm.copyWith(color: ink),
          ),
        ),
        if (occupant != null)
          AppPebble(
            initials: occupant.initials,
            joinOrder: occupant.joinOrder,
            semanticLabel: occupant.semanticLabel,
            size: AppPebbleSize.s28,
          )
        else if (takenLabel != null)
          Flexible(
            child: Text(
              takenLabel,
              style: AppTypography.caption.copyWith(color: muted),
            ),
          )
        else ...[
          const AppStatusDot(status: AppDotStatus.home),
          Flexible(
            child: Text(
              freeLabel,
              style: AppTypography.caption.copyWith(color: muted),
            ),
          ),
        ],
      ],
    );

    return PressFeedback(
      key: Key('room.chip.${room.id}'),
      enabled: onTap != null,
      child: DecoratedBox(
        decoration: selected
            ? BoxDecoration(
                color: scheme.primary,
                borderRadius: _radius,
                boxShadow: AppShadows.navActive,
              )
            : ClayDecoration.of(context, borderRadius: _radius),
        child: TextButton(
          onPressed: onTap,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(
              Size(AppSizes.minTarget, AppSizes.minTarget),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
            ),
            shape: const WidgetStatePropertyAll(_shape),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: WidgetStatePropertyAll(ink),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Semantics(
            selected: selected,
            label: semanticLabel,
            excludeSemantics: true,
            child: content,
          ),
        ),
      ),
    );
  }
}
