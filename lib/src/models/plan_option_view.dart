import 'package:flutter/foundation.dart';

/// One option of the plan selector, as the paywall draws it.
///
/// Plain immutable data owned by this package. [id] is the stable plan id
/// that widget keys are built from. [title] names the plan ("Yearly"),
/// [price] is the amount as the store formats it ("39,99 €"), [period] says
/// what it covers ("per year") and [badge], when there is one, is a short
/// highlight ("Best value"). [semanticLabel] is what assistive technology
/// says for the option ("Yearly, 39,99 € per year"), in the word order and
/// punctuation of the app's language. All of them arrive localized by the app,
/// which owns prices, currencies and offers: the design system formats and
/// joins nothing.
@immutable
class PlanOptionView {
  const new({
    required this.id,
    required this.title,
    required this.price,
    required this.period,
    required this.semanticLabel,
    this.badge,
  }) : assert(id != '', 'A plan option needs an id'),
       assert(title != '', 'A plan option needs a title'),
       assert(price != '', 'A plan option needs a price'),
       assert(period != '', 'A plan option needs a period'),
       assert(semanticLabel != '', 'A plan option needs a spoken label'),
       assert(badge != '', 'A badge is null or has text');

  final String id;
  final String title;
  final String price;
  final String period;
  final String semanticLabel;
  final String? badge;

  @override
  bool operator ==(Object other) =>
      other is PlanOptionView &&
      other.id == id &&
      other.title == title &&
      other.price == price &&
      other.period == period &&
      other.semanticLabel == semanticLabel &&
      other.badge == badge;

  @override
  int get hashCode =>
      Object.hash(id, title, price, period, semanticLabel, badge);
}
