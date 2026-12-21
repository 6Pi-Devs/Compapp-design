import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

PlanEntryView _view({
  String id = 'kitchen',
  String title = 'Clean the kitchen',
  String? caption = 'Kitchen · every week',
  String tickLabel = 'Add Clean the kitchen to the plan',
  bool ticked = false,
}) => PlanEntryView(
  id: id,
  title: title,
  caption: caption,
  tickLabel: tickLabel,
  ticked: ticked,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(id: 'bath'),
      _view(title: 'Clean the bathroom'),
      _view(caption: null),
      _view(tickLabel: 'Pick it'),
      _view(ticked: true),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('an entry has no caption and is not ticked unless told', () {
    const entry = PlanEntryView(
      id: 'kitchen',
      title: 'Clean the kitchen',
      tickLabel: 'Add it',
    );

    expect(entry.caption, isNull);
    expect(entry.ticked, isFalse);
  });

  test('needs an id, a title and a spoken tick label', () {
    expect(() => _view(id: ''), throwsAssertionError);
    expect(() => _view(title: ''), throwsAssertionError);
    expect(() => _view(tickLabel: ''), throwsAssertionError);
  });
}
