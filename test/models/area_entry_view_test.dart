import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

AreaEntryView _view({
  String id = 'kitchen',
  String title = 'Kitchen',
  String lastCleaned = 'Cleaned 3 days ago',
  int? ageDays = 3,
}) => AreaEntryView(
  id: id,
  title: title,
  lastCleaned: lastCleaned,
  ageDays: ageDays,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(id: 'bath'),
      _view(title: 'Bathroom'),
      _view(lastCleaned: 'Cleaned today'),
      _view(ageDays: null),
      _view(ageDays: 4),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('has no age unless told', () {
    const area = AreaEntryView(
      id: 'balcony',
      title: 'Balcony',
      lastCleaned: 'Never cleaned',
    );

    expect(area.ageDays, isNull);
  });

  test('needs an id and a title, and an age is never negative', () {
    expect(() => _view(id: ''), throwsAssertionError);
    expect(() => _view(title: ''), throwsAssertionError);
    expect(() => _view(ageDays: -1), throwsAssertionError);
    expect(_view(ageDays: 0).ageDays, 0);
  });
}
