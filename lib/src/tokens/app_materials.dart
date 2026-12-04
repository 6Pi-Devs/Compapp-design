/// The numbers of the translucent material (`material.*`). Its colours are
/// `AppColors.glass` and its edges and shadows `AppShadows.glass*`.
abstract final class AppMaterials {
  /// Blur sigma of the backdrop under Glass (`material.glass-blur`), the CSS
  /// `blur(22px)`. Never more: it is the performance budget of Glass.
  static const double glassBlur = 22;

  /// Saturation of the blurred backdrop under Glass
  /// (`material.glass-saturation`), the CSS `saturate(1.7)`, applied after the
  /// blur.
  static const double glassSaturation = 1.7;

  /// Every token by its JSON name, checked by the parity test.
  static const Map<String, double> values = {
    'glass-blur': glassBlur,
    'glass-saturation': glassSaturation,
  };
}
