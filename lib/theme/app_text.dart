import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Text styles. The website uses Poppins for headings and Inter for body text.
/// Those fonts are not bundled yet, so the iPhone's built-in font is used.
/// Once the font files are added to pubspec.yaml, set the two names below.
class AppText {
  AppText._();

  static const String? headingFont = null; // later: 'Poppins'
  static const String? bodyFont = null; // later: 'Inter'

  static const TextStyle eyebrow = TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w700,
    fontSize: 12,
    letterSpacing: 1.4,
    color: AppColors.azureDeep,
  );

  static const TextStyle heroHeadline = TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w800,
    fontSize: 36,
    height: 1.15,
    color: AppColors.ink,
  );

  static const TextStyle heroSub = TextStyle(
    fontFamily: bodyFont,
    fontSize: 17,
    height: 1.55,
    color: AppColors.inkSoft,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w700,
    fontSize: 26,
    height: 1.2,
    color: AppColors.ink,
  );

  static const TextStyle sectionBody = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    height: 1.55,
    color: AppColors.inkSoft,
  );

  static const TextStyle button = TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  static const TextStyle loadingTitle = TextStyle(
    fontFamily: headingFont,
    fontWeight: FontWeight.w800,
    fontSize: 28,
    color: AppColors.ink,
  );
}
