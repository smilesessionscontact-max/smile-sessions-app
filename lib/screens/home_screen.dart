import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'discography_screen.dart';
import 'socials_screen.dart';

/// The landing page. Wording comes from the Smile Sessions website.
///
/// Spec: Technical Spec, Section 6, UX and screens: Home introduces Smile
/// Sessions and gives navigation to the Discography and Socials pages.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Key seePlaylistsKey = Key('home-see-playlists');
  static const Key followAlongKey = Key('home-follow-along');
  static const Key browseDiscographyKey = Key('home-browse-discography');

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Eyebrow('What You Listen to Matters'),
                  const SizedBox(height: 16),
                  const Text.rich(
                    TextSpan(
                      text: 'Music that sounds good ',
                      children: [
                        TextSpan(
                          text: 'and does you good.',
                          style: TextStyle(color: AppColors.azureDeep),
                        ),
                      ],
                    ),
                    key: Key('home-headline'),
                    style: AppText.heroHeadline,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Smile Sessions is an all in one uplifting platform. '
                    'Curating the same energy you love, minus the messages that drag you down.',
                    style: AppText.heroSub,
                  ),
                  const SizedBox(height: 28),
                  _primaryButton(
                    key: seePlaylistsKey,
                    label: 'See the Playlists',
                    onPressed: () => _open(context, const DiscographyScreen()),
                  ),
                  const SizedBox(height: 12),
                  _secondaryButton(
                    key: followAlongKey,
                    label: 'Follow Along',
                    onPressed: () => _open(context, const SocialsScreen()),
                  ),
                  const SizedBox(height: 36),
                  const _HeroArt(),
                  const SizedBox(height: 48),
                  const _Eyebrow("What we're about"),
                  const SizedBox(height: 16),
                  const Text(
                    'Modern music, curated for how it makes you feel',
                    style: AppText.sectionTitle,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Smile Sessions is a space to find music that carries a positive and '
                    "uplifting message. No lectures - just good music that's good for you.",
                    style: AppText.sectionBody,
                  ),
                  const SizedBox(height: 24),
                  _primaryButton(
                    key: browseDiscographyKey,
                    label: 'Browse the Discography',
                    onPressed: () => _open(context, const DiscographyScreen()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The key goes on the button itself so screen readers and tests see it.
  static Widget _primaryButton({
    required Key key,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        key: key,
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryButton,
          foregroundColor: AppColors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: AppText.button,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }

  static Widget _secondaryButton({
    required Key key,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        key: key,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.ink,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          side: BorderSide(
            color: AppColors.ink.withValues(alpha: 0.15),
            width: 2,
          ),
          textStyle: AppText.button,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// The small pale-blue label above a heading.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.azure.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Text(text, style: AppText.eyebrow),
      ),
    );
  }
}

/// The logo on a white rounded card.
class _HeroArt extends StatelessWidget {
  const _HeroArt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.10),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Image.asset(
                'assets/images/smile-sessions-logo.png',
                key: const Key('home-logo'),
                semanticLabel: 'Smile Sessions logo',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
