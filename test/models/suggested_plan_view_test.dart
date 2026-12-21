import 'package:compapp_design/compapp_design.dart';
import 'package:flutter_test/flutter_test.dart';

PlanEntryView _entry(String id, {bool ticked = false}) =>
    PlanEntryView(id: id, title: id, tickLabel: 'Add $id', ticked: ticked);

SuggestedPlanView _view({
  String title = 'Suggested plan',
  List<PlanEntryView>? entries,
  String selectedCount = '1 of 2 selected',
  String createLabel = 'Create tasks',
  bool busy = false,
  String? busyLabel,
}) => SuggestedPlanView(
  title: title,
  entries: entries ?? [_entry('kitchen', ticked: true), _entry('bath')],
  selectedCount: selectedCount,
  createLabel: createLabel,
  busy: busy,
  busyLabel: busyLabel,
);

void main() {
  test('two views with the same data are equal and hash alike', () {
    expect(_view(), _view());
    expect(_view().hashCode, _view().hashCode);
  });

  test('every field takes part in equality', () {
    for (final other in [
      _view(title: 'Plan'),
      _view(entries: [_entry('kitchen', ticked: true)]),
      _view(entries: [_entry('kitchen'), _entry('bath')]),
      _view(selectedCount: '2 of 2 selected'),
      _view(createLabel: 'Create'),
      _view(busy: true, busyLabel: 'Creating'),
      _view(busyLabel: 'Creating'),
    ]) {
      expect(other, isNot(_view()));
    }
  });

  test('is idle unless told', () {
    expect(_view().busy, isFalse);
    expect(_view().busyLabel, isNull);
  });

  test('needs a heading, a button label and a busy label while busy', () {
    expect(() => _view(title: ''), throwsAssertionError);
    expect(() => _view(createLabel: ''), throwsAssertionError);
    expect(() => _view(busy: true), throwsAssertionError);
    expect(() => _view(busy: true, busyLabel: ''), throwsAssertionError);
    expect(_view(busy: true, busyLabel: 'Creating').busy, isTrue);
  });
}
