import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

ShoppingEntryView _view({
  String id = 'milk',
  String name = 'Milk',
  String? quantity = '2 litres',
  String addedBy = 'Added by Ana',
  bool ticked = false,
  bool busy = false,
}) => ShoppingEntryView(
  id: id,
  name: name,
  quantity: quantity,
  addedBy: addedBy,
  ticked: ticked,
  busy: busy,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(id: 'bread'),
      _view(name: 'Bread'),
      _view(quantity: null),
      _view(addedBy: 'Added by Carlos'),
      _view(ticked: true),
      _view(busy: true),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('an entry is to buy and idle unless told otherwise', () {
    const entry = ShoppingEntryView(
      id: 'milk',
      name: 'Milk',
      addedBy: 'Added by Ana',
    );

    expect(entry.quantity, isNull);
    expect(entry.ticked, isFalse);
    expect(entry.busy, isFalse);
  });

  test('needs an id and a name', () {
    expect(() => _view(id: ''), throwsAssertionError);
    expect(() => _view(name: ''), throwsAssertionError);
  });
}
