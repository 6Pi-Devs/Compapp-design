import 'dart:io';

import 'package:compapp_design/compapp_design.dart';
import 'package:compapp_design/src/foundation/accessibility_preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Read = ({bool motion, bool transparency, bool contrast});

/// Reports what [AccessibilityPreferences] answers at this point of the tree
/// on every build.
class _Probe extends StatelessWidget {
  const new(this.onRead);

  final ValueChanged<_Read> onRead;

  @override
  Widget build(BuildContext context) {
    onRead((
      motion: AccessibilityPreferences.reduceMotionOf(context),
      transparency: AccessibilityPreferences.reduceTransparencyOf(context),
      contrast: AccessibilityPreferences.highContrastOf(context),
    ));
    return const SizedBox();
  }
}

Widget _tree({
  required ValueChanged<_Read> onRead,
  MediaQueryData media = const MediaQueryData(),
  bool scope = false,
  bool? reduceMotion,
  bool? reduceTransparency,
  bool? highContrast,
  Widget? probe,
}) {
  var child = probe ?? _Probe(onRead);
  if (scope) {
    child = AppAccessibilityScope(
      reduceMotion: reduceMotion,
      reduceTransparency: reduceTransparency,
      highContrast: highContrast,
      child: child,
    );
  }
  return MediaQuery(data: media, child: child);
}

void main() {
  late _Read read;
  late int builds;
  void onRead(_Read value) {
    read = value;
    builds++;
  }

  setUp(() => builds = 0);

  group('without a scope', () {
    testWidgets('every setting is off by default', (tester) async {
      await tester.pumpWidget(_tree(onRead: onRead));

      expect(read, (motion: false, transparency: false, contrast: false));
    });

    testWidgets('reduce motion follows MediaQuery.disableAnimations', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tree(
          onRead: onRead,
          media: const MediaQueryData(disableAnimations: true),
        ),
      );

      expect(read.motion, isTrue);
    });

    testWidgets('reduce motion follows the platform reduceMotion (iOS)', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(_tree(onRead: onRead));

      expect(read.motion, isTrue);
    });

    testWidgets('high contrast follows MediaQuery and turns on reduce '
        'transparency', (tester) async {
      await tester.pumpWidget(
        _tree(onRead: onRead, media: const MediaQueryData(highContrast: true)),
      );

      expect(read, (motion: false, transparency: true, contrast: true));
    });
  });

  group('with a scope', () {
    testWidgets('a value the app gives wins over MediaQuery', (tester) async {
      await tester.pumpWidget(
        _tree(
          onRead: onRead,
          media: const MediaQueryData(
            disableAnimations: true,
            highContrast: true,
          ),
          scope: true,
          reduceMotion: false,
          reduceTransparency: false,
          highContrast: false,
        ),
      );

      expect(read, (motion: false, transparency: false, contrast: false));
    });

    testWidgets('reduce transparency from the app, with high contrast off', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tree(onRead: onRead, scope: true, reduceTransparency: true),
      );

      expect(read, (motion: false, transparency: true, contrast: false));
    });

    testWidgets('null values follow MediaQuery', (tester) async {
      await tester.pumpWidget(
        _tree(
          onRead: onRead,
          media: const MediaQueryData(
            disableAnimations: true,
            highContrast: true,
          ),
          scope: true,
        ),
      );

      expect(read, (motion: true, transparency: true, contrast: true));
    });

    testWidgets('a dependent rebuilds when a value of the scope changes', (
      tester,
    ) async {
      final probe = _Probe(onRead);
      await tester.pumpWidget(_tree(onRead: onRead, scope: true, probe: probe));
      expect(read.transparency, isFalse);
      final before = builds;

      await tester.pumpWidget(
        _tree(
          onRead: onRead,
          scope: true,
          probe: probe,
          reduceTransparency: true,
        ),
      );

      expect(builds, before + 1);
      expect(read.transparency, isTrue);
    });

    testWidgets('a dependent does not rebuild when nothing changes', (
      tester,
    ) async {
      // The same instance, so only the scope can make it rebuild.
      final probe = _Probe(onRead);
      await tester.pumpWidget(
        _tree(onRead: onRead, scope: true, highContrast: true, probe: probe),
      );
      final before = builds;

      await tester.pumpWidget(
        _tree(onRead: onRead, scope: true, highContrast: true, probe: probe),
      );

      expect(builds, before);
    });

    testWidgets('the platform turning Reduce Motion on applies at once', (
      tester,
    ) async {
      await tester.pumpWidget(_tree(onRead: onRead, scope: true));
      expect(read.motion, isFalse);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();

      expect(read.motion, isTrue);

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();

      expect(read.motion, isFalse);
    });
  });

  test('no component reads these settings around the reader', () {
    final banned = RegExp(
      r'disableAnimations|(?<!AccessibilityPreferences\.)highContrast|'
      'HighContrast|accessibilityFeatures|'
      'AccessibilityOverrides|AppAccessibilityScope',
    );
    final offenders = [
      for (final level in const [
        'atoms',
        'molecules',
        'organisms',
        'templates',
      ])
        for (final file in Directory(
          'lib/src/$level',
        ).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              banned.hasMatch(file.readAsStringSync()))
            file.path.replaceAll(r'\', '/'),
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'components read reduce motion, reduce transparency and high '
          'contrast only through AccessibilityPreferences',
    );
  });
}
