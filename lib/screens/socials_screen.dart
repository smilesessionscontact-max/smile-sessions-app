import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../data/social_links.dart';
import '../services/link_opener.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/open_link.dart';

/// The Socials page: one big button per Smile Sessions profile.
/// Spec: docs/specs/phase-3-discography-socials.md (SO-1 to SO-6).
class SocialsScreen extends StatelessWidget {
  const SocialsScreen({super.key, required this.linkOpener});

  final LinkOpener linkOpener;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Socials')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Follow along', style: AppText.sectionTitle),
                  const SizedBox(height: 8),
                  const Text(
                    'Find Smile Sessions wherever you listen and scroll.',
                    style: AppText.sectionBody,
                  ),
                  const SizedBox(height: 24),
                  for (final link in socialLinks) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: Key(link.keyName),
                        onPressed: () => openLinkOrExplain(
                          context,
                          linkOpener,
                          link.url,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size(0, 56),
                          shape: const StadiumBorder(),
                          textStyle: AppText.button,
                        ),
                        child: Text(link.platform),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
