import 'package:flutter/widgets.dart';

/// The one place a component asks whether the text scale is large enough to
/// switch to its large-text layout. A component never compares
/// `MediaQuery.textScalerOf(context).scale(...)` with a breakpoint itself.
abstract final class TextScale {
  /// From this text scale up a row gives up its side-by-side layout.
  static const double large = 1.3;

  /// From this text scale up a layout falls back to its plain or stacked form.
  static const double extraLarge = 1.5;

  /// Whether the text scale is [threshold] or more for text of [probe] font
  /// size, the size of the text that wraps. A non-linear scaler grows
  /// differently by size, so the ratio is taken at that size.
  static bool atLeast(
    BuildContext context,
    double threshold, {
    required double probe,
  }) => MediaQuery.textScalerOf(context).scale(probe) / probe >= threshold;
}
