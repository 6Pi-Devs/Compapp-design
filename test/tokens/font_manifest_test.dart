import 'dart:convert';
import 'dart:io';

import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/bundled_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const prefix = 'packages/compapp_design/';

  Future<Map<String, List<String>>> declaredAssets() async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;
    return {
      for (final family in manifest.cast<Map<String, dynamic>>())
        (family['family'] as String).replaceFirst(prefix, ''): [
          for (final font
              in (family['fonts'] as List<dynamic>)
                  .cast<Map<String, dynamic>>())
            (font['asset'] as String).replaceFirst(prefix, ''),
        ],
    };
  }

  test('pubspec declares only the families AppTypography uses', () async {
    final used = {
      for (final style in AppTypography.values.values)
        style.fontFamily!.replaceFirst(prefix, ''),
    };

    expect(
      (await declaredAssets()).keys.toSet()..remove('MaterialIcons'),
      used,
    );
  });

  test('each family is one variable font whose wght axis covers every weight '
      'AppTypography uses, and has tabular figures', () async {
    final assets = await declaredAssets();

    for (final MapEntry(key: token, value: style)
        in AppTypography.values.entries) {
      final family = style.fontFamily!.replaceFirst(prefix, '');
      final files = assets[family]!;
      expect(files, hasLength(1), reason: family);
      final font = _OpenTypeFont(File(files.single).readAsBytesSync());
      final (min, max) = font.weightAxis()!;
      final weight = style.fontWeight!.value;
      expect(
        weight >= min && weight <= max,
        isTrue,
        reason: 'font.$token: $family $weight outside $min to $max',
      );
      expect(font.gsubFeatures(), contains('tnum'), reason: family);
    }
  });

  test('no style sets a font variation, so fontWeight drives wght', () {
    for (final MapEntry(key: token, value: style)
        in AppTypography.values.entries) {
      expect(style.fontVariations ?? const [], isEmpty, reason: 'font.$token');
    }
  });

  group('with the bundled fonts', () {
    setUpAll(loadBundledFonts);

    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    test('fontWeight reaches the wght axis of both families', () {
      for (final style in [AppTypography.body, AppTypography.title]) {
        const text = 'Washing machine';
        expect(
          widthOf(text, style.copyWith(fontWeight: FontWeight.w800)),
          greaterThan(
            widthOf(text, style.copyWith(fontWeight: FontWeight.w400)),
          ),
          reason: style.fontFamily,
        );
      }
    });

    test('digits are tabular in both families', () {
      for (final style in [AppTypography.numeral, AppTypography.caption]) {
        expect(
          widthOf('11', style),
          closeTo(widthOf('88', style), 1e-6),
          reason: style.fontFamily,
        );
      }
    });
  });
}

/// Reads the two tables the tests need from a TrueType file.
class _OpenTypeFont {
  new(Uint8List bytes) : _data = ByteData.sublistView(bytes);

  final ByteData _data;

  int? _table(String tag) {
    final count = _data.getUint16(4);
    for (var i = 0; i < count; i++) {
      final record = 12 + 16 * i;
      if (_tag(record) == tag) return _data.getUint32(record + 8);
    }
    return null;
  }

  String _tag(int offset) => String.fromCharCodes([
    for (var i = 0; i < 4; i++) _data.getUint8(offset + i),
  ]);

  /// The min and max of the `wght` axis of the `fvar` table, or null.
  (double, double)? weightAxis() {
    final fvar = _table('fvar');
    if (fvar == null) return null;
    final axes = fvar + _data.getUint16(fvar + 4);
    final count = _data.getUint16(fvar + 8);
    final size = _data.getUint16(fvar + 10);
    for (var i = 0; i < count; i++) {
      final axis = axes + i * size;
      if (_tag(axis) == 'wght') {
        return (
          _data.getInt32(axis + 4) / 65536,
          _data.getInt32(axis + 12) / 65536,
        );
      }
    }
    return null;
  }

  /// The feature tags of the `GSUB` table.
  Set<String> gsubFeatures() {
    final gsub = _table('GSUB');
    if (gsub == null) return const {};
    final list = gsub + _data.getUint16(gsub + 6);
    final count = _data.getUint16(list);
    return {for (var i = 0; i < count; i++) _tag(list + 2 + 6 * i)};
  }
}
