import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

AreaEntryView _area(String id, {int? ageDays = 2}) =>
    AreaEntryView(id: id, title: id, lastCleaned: 'Cleaned', ageDays: ageDays);

AreaOverviewView _view({
  String title = 'Areas',
  List<AreaEntryView>? areas,
  AreaEntryView? unassigned,
}) => AreaOverviewView(
  title: title,
  areas: areas ?? [_area('kitchen'), _area('bath')],
  unassigned: unassigned,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
    expect(
      _view(unassigned: _area('none', ageDays: null)),
      _view(unassigned: _area('none', ageDays: null)),
    );
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(title: 'Rooms'),
      _view(areas: [_area('kitchen')]),
      _view(areas: [_area('bath'), _area('kitchen')]),
      _view(areas: [_area('kitchen'), _area('bath', ageDays: 9)]),
      _view(unassigned: _area('none')),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('has no row for the tasks without an area unless told', () {
    expect(_view().unassigned, isNull);
  });

  test('needs a heading', () {
    expect(() => _view(title: ''), throwsAssertionError);
  });
}
