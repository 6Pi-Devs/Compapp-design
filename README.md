# Compapp Design

Design system for the [Compapp](https://github.com/6Pi-Devs/Compapp-app) Flutter app: design tokens, a Material 3 theme and atomic widgets, cataloged in Widgetbook.

The visual direction is **Design 2.0 · Glasshouse**, official since 2026-12-04: the home is a glass model lit from inside by the people in it. It lives in the [Claude Design canvas](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo), on the pages [Official · Design 2.0 Glasshouse](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo#page-g2) (the screens) and [Official · 2.0 system & feasibility](https://claude.ai/artifact/XRN3NJsKyxv3FgVhGgFPpo#page-g2sys) (tokens, materials, motion and the rollout). The decision and the implementation backlog are tracked in [Compapp-app#225](https://github.com/6Pi-Devs/Compapp-app/issues/225). The rollout is in progress, so some components still show the previous look (v1, "Living Floorplan"): [AGENTS.md](AGENTS.md#design-direction) lists which, and the material and motion rules every change follows.

**Catalog:** <https://6pi-devs.github.io/Compapp-design/>. It deploys on every push to `main` that touches the catalog (`lib/`, `widgetbook/`, `fonts/`, `shaders/` or the pubspec files).

## Use it from the app

The package is not published to pub.dev. The app depends on it through git, pinned to a release tag:

```yaml
dependencies:
  compapp_design:
    git:
      url: https://github.com/6Pi-Devs/Compapp-design.git
      ref: vX.Y.Z
```

Bump the tag to upgrade. Releases and their notes are listed on the [Releases page](https://github.com/6Pi-Devs/Compapp-design/releases).

```dart
import 'package:compapp_design/compapp_design.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  CompappDesign.registerLicenses(); // lists the bundled OFL fonts in the license page
  runApp(
    MaterialApp(
      theme: CompappTheme.light,
      darkTheme: CompappTheme.dark,
      home: const Placeholder(),
    ),
  );
}
```

The package is built on the standalone [`material_ui`](https://pub.dev/packages/material_ui) package, not on the bundled `package:flutter/material.dart`. The two define different `ThemeData`, `MaterialApp` and `MaterialLocalizations` types, so an app that uses this package imports `material_ui` too (`GlobalMaterialLocalizations.delegates` comes from it as well) and adds it to its own `pubspec.yaml`.

Read colors from `Theme.of(context).colorScheme`, or `context.appColors` for the colors without a Material slot: the Air mesh, glass, the signals (ember, mint) and the member lights. Spacing, radius, motion and sizes come from `AppSpacing`, `AppRadius`, `AppMotion` and `AppSizes`. Each motion token and spring in `AppMotion` carries its reduce motion equivalent.

## Develop

Requires Flutter 3.50.2 (see `pubspec.yaml`).

| Task | Command |
|------|---------|
| Install | `flutter pub get` |
| Format | `dart format $(git ls-files '*.dart')` |
| Analyze | `flutter analyze --fatal-infos` |
| Test | `flutter test` |

## Catalog

The components are cataloged in Widgetbook, a separate Flutter app in `widgetbook/` that depends on this package by path.

```sh
cd widgetbook
flutter pub get
flutter run -d chrome
```

Use the addons to switch light and dark, English and Spanish, text scale and phone viewports. Every component has a `playground` use case with a knob for each prop, to try it by hand. The other use cases are fixed (one per variant x state) and drive the golden and accessibility tests:

| Task | Command (in `widgetbook/`) |
|------|----------------------------|
| Test | `flutter test` |

The published catalog is built by the `Widgetbook Pages` workflow (`flutter build web --release --base-href /Compapp-design/`). It waits for a green `ci.yml` run on the same commit before it deploys.

The committed goldens are Linux renders: Linux CI is the only reference platform. On other operating systems a local run compares with a tolerance and cannot write CI goldens. To add or update one, push, let CI fail, then run `rm -rf widgetbook/test/goldens/ci && gh run download <run-id> -n ci-goldens -D widgetbook/test/goldens/ci` (the artifact holds every golden and `gh` will not overwrite files), review the images with `git status` and `git diff --stat`, and commit them. Never commit a golden rendered outside Linux. See [AGENTS.md](AGENTS.md) for the details.

## Release

The git tag is the only version. A `feat` since the last tag bumps the minor version, anything else the patch (breaking changes: major from 1.0.0, minor before). See [AGENTS.md](AGENTS.md#releases).

1. Merge to `main`.
2. Run the Release workflow on `main`: `gh workflow run release.yml --ref main` (add `-f dry_run=true` to only print the version), or the Actions tab. CI must be green on that commit: a later push cancels pending runs, so re-run a cancelled one first.
3. It tags the commit and creates the GitHub Release with generated notes, built from PR titles, so give each PR a Conventional Commit title with the highest type among its commits.
4. In the app, bump the `ref` in `pubspec.yaml`, run `flutter pub get`, and commit `pubspec.yaml` and `pubspec.lock`.

Preview the next version locally with `git fetch --tags && dart tool/next_version.dart`.

## Contributing

Read [AGENTS.md](AGENTS.md) first. It covers the atomic levels, import rules, token rules, the component manifest and the Definition of Done. It applies to humans and AI agents alike.
