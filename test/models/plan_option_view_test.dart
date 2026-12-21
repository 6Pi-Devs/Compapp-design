import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

PlanOptionView _view({
  String id = 'a',
  String title = 'A',
  String price = '1',
  String period = 'month',
  String semanticLabel = 'A, 1 per month',
  String? badge,
}) => PlanOptionView(
  id: id,
  title: title,
  price: price,
  period: period,
  semanticLabel: semanticLabel,
  badge: badge,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(id: 'b'),
      _view(title: 'B'),
      _view(price: '2'),
      _view(period: 'year'),
      _view(semanticLabel: 'A, 1 each month'),
      _view(badge: 'Best value'),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('empty strings are refused', () {
    expect(() => _view(id: ''), throwsAssertionError);
    expect(() => _view(title: ''), throwsAssertionError);
    expect(() => _view(price: ''), throwsAssertionError);
    expect(() => _view(period: ''), throwsAssertionError);
    expect(() => _view(semanticLabel: ''), throwsAssertionError);
    expect(() => _view(badge: ''), throwsAssertionError);
  });
}
