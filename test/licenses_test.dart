import 'package:compapp_design/compapp_design.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registerLicenses exposes the OFL text of both bundled fonts', () async {
    CompappDesign.registerLicenses();
    CompappDesign.registerLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final byPackage = {
      for (final entry in entries)
        for (final package in entry.packages) package: entry,
    };

    expect(byPackage.keys, containsAll(['Unbounded', 'Figtree']));
    expect(byPackage.keys, isNot(contains('Bricolage Grotesque')));
    expect(byPackage.keys, isNot(contains('Instrument Sans')));
    for (final (font, copyright) in [
      ('Unbounded', 'Copyright 2022 The Unbounded Project Authors'),
      ('Figtree', 'Copyright 2022 The Figtree Project Authors'),
    ]) {
      final text = byPackage[font]!.paragraphs.map((p) => p.text).join();
      expect(text, contains('SIL OPEN FONT LICENSE'), reason: font);
      expect(text, contains(copyright), reason: font);
    }
  });
}
