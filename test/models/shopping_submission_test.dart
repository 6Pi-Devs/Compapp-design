import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two submissions with the same data are equal and hash alike', () {
    const a = ShoppingSubmission(name: 'Milk', quantity: '2 litres');
    const b = ShoppingSubmission(name: 'Milk', quantity: '2 litres');

    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('every field takes part in equality', () {
    const base = ShoppingSubmission(name: 'Milk', quantity: '2 litres');

    expect(
      base,
      isNot(const ShoppingSubmission(name: 'Bread', quantity: '2 litres')),
    );
    expect(
      base,
      isNot(const ShoppingSubmission(name: 'Milk', quantity: '1 litre')),
    );
    expect(base, isNot(const ShoppingSubmission(name: 'Milk')));
  });

  test('the quantity is optional', () {
    expect(const ShoppingSubmission(name: 'Milk').quantity, isNull);
  });

  test('a blank name or quantity is a mistake the debug build reports', () {
    expect(() => ShoppingSubmission(name: ''), throwsAssertionError);
    expect(
      () => ShoppingSubmission(name: 'Milk', quantity: ''),
      throwsAssertionError,
    );
  });
}
