import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

TurnView _view({
  String id = 'a',
  String title = 'A',
  String? assigneeLine = 'Irene',
  String? lateLabel,
}) => TurnView(
  id: id,
  title: title,
  assigneeLine: assigneeLine,
  lateLabel: lateLabel,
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
      _view(assigneeLine: null),
      _view(lateLabel: 'Late'),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('a turn is late only with a late label', () {
    expect(_view().late, isFalse);
    expect(_view(lateLabel: 'Late').late, isTrue);
  });

  test('empty strings are refused', () {
    expect(() => _view(id: ''), throwsAssertionError);
    expect(() => _view(title: ''), throwsAssertionError);
    expect(() => _view(assigneeLine: ''), throwsAssertionError);
    expect(() => _view(lateLabel: ''), throwsAssertionError);
  });
}
