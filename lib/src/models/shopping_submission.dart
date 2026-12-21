import 'package:flutter/foundation.dart';

/// What the add field of the shopping list adds: the [name] of the entry and
/// its [quantity], both without the spaces around them, the quantity null when
/// the field was left blank.
///
/// It is the one argument of `ShoppingAddField.onSubmit`.
@immutable
class ShoppingSubmission {
  const new({required this.name, this.quantity})
    : assert(name != '', 'A submission needs a name'),
      assert(quantity != '', 'A blank quantity is null');

  final String name;
  final String? quantity;

  @override
  bool operator ==(Object other) =>
      other is ShoppingSubmission &&
      other.name == name &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(name, quantity);
}
