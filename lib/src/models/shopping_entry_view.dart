import 'package:flutter/foundation.dart';

/// An entry of the shared shopping list, as the design system draws it.
///
/// Plain immutable data owned by this package. [id] is the stable entry id
/// that widget keys are built from. [name], [quantity] ("2 litres", null when
/// the entry has none) and [addedBy] (the caption under the name, "Added by
/// Ana") are the texts to show, already worded and localized by the app.
/// [ticked] says the entry was bought, and [busy] that a change of it is
/// being saved.
@immutable
class ShoppingEntryView {
  const new({
    required this.id,
    required this.name,
    required this.addedBy,
    this.quantity,
    this.ticked = false,
    this.busy = false,
  }) : assert(id != '', 'An entry needs an id for its keys'),
       assert(name != '', 'An entry needs a name to show');

  final String id;
  final String name;
  final String? quantity;
  final String addedBy;
  final bool ticked;
  final bool busy;

  @override
  bool operator ==(Object other) =>
      other is ShoppingEntryView &&
      other.id == id &&
      other.name == name &&
      other.quantity == quantity &&
      other.addedBy == addedBy &&
      other.ticked == ticked &&
      other.busy == busy;

  @override
  int get hashCode => Object.hash(id, name, quantity, addedBy, ticked, busy);
}
