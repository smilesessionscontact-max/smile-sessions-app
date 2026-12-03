import 'package:flutter/widgets.dart';

/// Smile Sessions colors, taken from the website's sky-blue palette.
class AppColors {
  AppColors._();

  static const Color skyLight = Color(0xFF7CC4EE);
  static const Color skyMid = Color(0xFF4CA9E0);
  static const Color azure = Color(0xFF2588CC);
  static const Color azureDeep = Color(0xFF145A91);
  static const Color navy = Color(0xFF0A2E4D);
  static const Color mist = Color(0xFFEAF6FC); // page background
  static const Color mistDim = Color(0xFFD2ECFA);
  static const Color ink = Color(0xFF14202E); // main text
  static const Color inkSoft = Color(0xFF51677E); // secondary text
  static const Color white = Color(0xFFFFFFFF);

  /// Fill of the primary button. This is the website's deep blue rather than
  /// its lighter azure, so white text on it passes WCAG AA (7.2:1 instead of
  /// 3.8:1). See test/theme/app_colors_test.dart.
  static const Color primaryButton = azureDeep;
}
