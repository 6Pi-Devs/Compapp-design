import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The bundled Material and Cupertino libraries define types that differ from
/// the ones in `material_ui` and `cupertino_ui`, so a file that imports them
/// would not take the theme this package builds.
final _bundled = RegExp(
  r'''^\s*(?:import|export)\s+['"]package:flutter/(?:material|cupertino)\.dart['"]''',
  multiLine: true,
);

void main() {
  test('no Dart file imports the bundled Material or Cupertino library', () {
    final offenders = <String>[
      for (final root in [
        'lib',
        'test',
        'tool',
        'widgetbook/lib',
        'widgetbook/test',
      ])
        if (Directory(root).existsSync())
          for (final entity in Directory(root).listSync(recursive: true))
            if (entity is File &&
                entity.path.endsWith('.dart') &&
                _bundled.hasMatch(entity.readAsStringSync()))
              entity.path,
    ];

    expect(offenders, isEmpty, reason: 'use material_ui and cupertino_ui');
  });
}
