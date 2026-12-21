import 'package:compapp_design/src/atoms/app_button.dart';
import 'package:compapp_design/src/models/app_icons.dart';
import 'package:compapp_design/src/tokens/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A stepper for a small whole number (bedrooms, bathrooms): a round minus
/// button, the [value] and a round plus button, in one bare row with no
/// surface of its own. It is meant to sit on a Clay card, and the row label
/// beside it belongs to the screen.
///
/// The buttons are secondary [AppButton.icon]s, 48 wide, with the minus on the
/// start side in either reading direction. At [min] the minus button is
/// disabled and at [max] the plus button is, with the disabled look of the
/// secondary button, and the value is always a number, so no state is told by
/// color alone. A null [onChanged] disables the whole counter. [value] is
/// controlled by the caller and must lie in [min] to [max].
///
/// The value is drawn in the title numeral style, which grows with the system
/// text scale and is never clamped, at least `AppSpacing.xl + AppSpacing.xs`
/// wide and centered, `AppSpacing.xs` from each button, so the buttons do not
/// move between one and two digits.
///
/// For assistive technology it is a group named by [semanticLabel] whose value
/// is [valueLabel] (the spoken value, such as "2 bedrooms"). The group is
/// adjustable: increase and decrease actions call [onChanged] with the value
/// one above or below, and are absent at the ends. The buttons keep their own
/// nodes, named [decrementLabel] and [incrementLabel], and the drawn number
/// adds nothing, so the value is not read twice.
///
/// After an increase or a decrease, assistive technology announces the new
/// value. [valueLabelOf] gives it the same wording as [valueLabel] ("3
/// bedrooms"); without it the announcement is the bare number.
class AppCounter extends StatelessWidget {
  const new({
    required this.value,
    required this.max,
    required this.onChanged,
    required this.semanticLabel,
    required this.valueLabel,
    required this.decrementLabel,
    required this.incrementLabel,
    this.valueLabelOf,
    this.min = 0,
    super.key,
  }) : assert(min <= max, 'min must not be above max'),
       assert(value >= min && value <= max, 'value must lie in min to max'),
       assert(semanticLabel != '', 'The group needs a spoken label'),
       assert(valueLabel != '', 'The group needs a spoken value'),
       assert(decrementLabel != '', 'The minus button needs a spoken label'),
       assert(incrementLabel != '', 'The plus button needs a spoken label');

  final int value;
  final int min;
  final int max;

  /// Called with the new value. Null disables the counter.
  final ValueChanged<int>? onChanged;
  final String semanticLabel;
  final String valueLabel;
  final String decrementLabel;
  final String incrementLabel;

  /// The spoken value for any number in [min] to [max], in the wording of
  /// [valueLabel]. Null announces the bare number.
  final String Function(int value)? valueLabelOf;

  static const double _valueMinWidth = AppSpacing.xl + AppSpacing.xs;

  VoidCallback? _step(int delta) {
    final callback = onChanged;
    final next = value + delta;
    if (callback == null || next < min || next > max) return null;
    return () => callback(next);
  }

  @override
  Widget build(BuildContext context) {
    final decrease = _step(-1);
    final increase = _step(1);
    final spoken = valueLabelOf ?? (number) => '$number';

    return Semantics(
      container: true,
      enabled: onChanged != null,
      label: semanticLabel,
      value: valueLabel,
      increasedValue: increase == null ? null : spoken(value + 1),
      decreasedValue: decrease == null ? null : spoken(value - 1),
      onIncrease: increase,
      onDecrease: decrease,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          AppButton.icon(
            key: const Key('counter.decrement'),
            icon: AppIcons.remove,
            semanticLabel: decrementLabel,
            onPressed: decrease,
            variant: AppButtonVariant.secondary,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _valueMinWidth),
            child: ExcludeSemantics(
              child: Text(
                '$value',
                key: const Key('counter.value'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge!
                    .copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
          AppButton.icon(
            key: const Key('counter.increment'),
            icon: AppIcons.add,
            semanticLabel: incrementLabel,
            onPressed: increase,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
