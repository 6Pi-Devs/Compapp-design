import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_parsing/path_parsing.dart';

void main() {
  test('defines the glyphs of the canvas boards, alert included', () {
    expect(AppIcons.values, hasLength(51));
    expect(AppIcons.values.map((icon) => icon.name), contains('alert'));
  });

  test('has the glyphs the Glasshouse artboards add', () {
    expect(
      AppIcons.values.map((icon) => icon.name),
      containsAll(<String>[
        'bell',
        'ask',
        'nudge',
        'play',
        'check',
        'back',
        'regenerate',
        'person',
        'lock',
      ]),
    );
  });

  test('has a glyph for every home setup item type but the generic one', () {
    expect(
      AppIcons.values.map((icon) => icon.name),
      containsAll(<String>[
        'washer',
        'dryer',
        'oven',
        'dishwasher',
        'fridge',
        'microwave',
        'hob',
        'vacuum',
        'iron',
        'dryingRack',
        'television',
        'gameConsole',
        'shower',
      ]),
    );
  });

  test('every glyph has its own path data', () {
    final paths = AppIcons.values.map((icon) => icon.pathData).toSet();
    expect(paths, hasLength(AppIcons.values.length));
  });

  test('only the directional glyphs mirror in right-to-left text', () {
    final mirrored = AppIcons.values
        .where((icon) => icon.matchTextDirection)
        .toSet();

    expect(mirrored, {AppIcons.back, AppIcons.forward, AppIcons.signOut});
  });

  test('lock matches the Account artboard bounds', () {
    expect(
      _boundsOf(AppIcons.lock),
      _rectCloseTo(const Rect.fromLTRB(5.5, 4.5, 18.5, 20)),
    );
  });

  test('trash spans the grid like the other outline glyphs', () {
    expect(
      _boundsOf(AppIcons.trash),
      _rectCloseTo(const Rect.fromLTRB(4.5, 3.5, 19.5, 20)),
    );
  });

  test('person matches the Account artboard bounds', () {
    expect(
      _boundsOf(AppIcons.person),
      _rectCloseTo(const Rect.fromLTRB(5, 5, 19, 19.5)),
    );
  });

  test('invite is a person with a plus at the side', () {
    expect(
      _boundsOf(AppIcons.invite),
      _rectCloseTo(const Rect.fromLTRB(2.5, 5, 21.5, 19.5)),
    );
  });

  test('split is a percent sign centred on the grid', () {
    expect(
      _boundsOf(AppIcons.split),
      _rectCloseTo(const Rect.fromLTRB(5, 5, 19, 19)),
    );
  });

  test('export is an arrow down into a tray', () {
    expect(
      _boundsOf(AppIcons.export),
      _rectCloseTo(const Rect.fromLTRB(5.5, 4.5, 18.5, 19.5)),
    );
  });

  const itemTypeBounds = <String, Rect>{
    'fridge': Rect.fromLTRB(5.5, 3, 18.5, 21),
    'microwave': Rect.fromLTRB(3.5, 6, 20.5, 18),
    'hob': Rect.fromLTRB(3.5, 3.5, 20.5, 20.5),
    'vacuum': Rect.fromLTRB(4, 3.5, 19, 20),
    'iron': Rect.fromLTRB(3.5, 7, 20.5, 19),
    'dryingRack': Rect.fromLTRB(4, 5, 20, 20.5),
    'television': Rect.fromLTRB(3.5, 4.5, 20.5, 20),
    'gameConsole': Rect.fromLTRB(3, 7, 21, 17),
    'shower': Rect.fromLTRB(4.5, 4, 19.5, 20.5),
  };
  for (final MapEntry(key: name, value: bounds) in itemTypeBounds.entries) {
    test('$name matches its drawn bounds', () {
      final icon = AppIcons.values.byName(name);

      expect(_boundsOf(icon), _rectCloseTo(bounds));
    });
  }

  for (final icon in AppIcons.values) {
    test('${icon.name} parses and stays inside the grid', () {
      final builder = _PathBuilder();
      writeSvgPathDataToPath(icon.pathData, builder);

      final bounds = builder.path.getBounds();
      // A straight stroke (the minus) has no area but still has a length.
      expect(bounds.longestSide, greaterThan(0));
      expect(
        bounds,
        _within(
          const Rect.fromLTWH(0, 0, AppIcons.gridSize, AppIcons.gridSize),
        ),
      );
    });
  }
}

Rect _boundsOf(AppIcons icon) {
  final builder = _PathBuilder();
  writeSvgPathDataToPath(icon.pathData, builder);
  return builder.path.getBounds();
}

Matcher _rectCloseTo(Rect expected) => predicate<Rect>(
  (bounds) =>
      (bounds.left - expected.left).abs() < 0.01 &&
      (bounds.top - expected.top).abs() < 0.01 &&
      (bounds.right - expected.right).abs() < 0.01 &&
      (bounds.bottom - expected.bottom).abs() < 0.01,
  'bounds close to $expected',
);

Matcher _within(Rect grid) => predicate<Rect>(
  (bounds) =>
      bounds.left >= grid.left &&
      bounds.top >= grid.top &&
      bounds.right <= grid.right &&
      bounds.bottom <= grid.bottom,
  'inside $grid',
);

class _PathBuilder implements PathProxy {
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}
