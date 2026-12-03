// Spec reference: Technical Spec, Section 3, Non-functional requirements,
// Accessibility: WCAG 2.1 Level AA. AA needs a contrast ratio of at least
// 4.5:1 for normal-sized text.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/theme/app_colors.dart';

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  const minimumForAa = 4.5;

  // The eyebrow label sits on a pale blue pill: azure at 12% over the page color.
  final eyebrowBackground =
      Color.alphaBlend(AppColors.azure.withValues(alpha: 0.12), AppColors.mist);

  final pairs = <String, List<Color>>{
    'body text on the page background': [AppColors.ink, AppColors.mist],
    'soft text on the page background': [AppColors.inkSoft, AppColors.mist],
    'accent headline words on the page background': [
      AppColors.azureDeep,
      AppColors.mist,
    ],
    'eyebrow label on its pale blue pill': [
      AppColors.azureDeep,
      eyebrowBackground,
    ],
    'primary button label on the button': [
      AppColors.white,
      AppColors.primaryButton,
    ],
    'secondary button label on the button': [AppColors.ink, AppColors.white],
  };

  group('TH-1 text colors meet WCAG 2.1 AA', () {
    pairs.forEach((name, colors) {
      test('$name has a contrast ratio of at least 4.5', () {
        expect(
          contrastRatio(colors[0], colors[1]),
          greaterThanOrEqualTo(minimumForAa),
        );
      });
    });
  });
}
