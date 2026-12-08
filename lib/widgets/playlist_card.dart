import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// One playlist on the Discography page, with a listen button per link.
/// Spec: docs/specs/phase-3-discography-socials.md (LB-1 to LB-5).
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({
    super.key,
    required this.playlist,
    required this.index,
    required this.onOpenLink,
    required this.onShare,
  });

  final Playlist playlist;

  /// Position in the list shown, used in the buttons' keys (`listen-<index>-<n>`).
  final int index;

  final void Function(String url) onOpenLink;

  /// Called with the Share button's on-screen rectangle, so the share sheet can
  /// appear next to it on iPad. Spec: docs/specs/feature-share-button.md.
  final void Function(Rect origin) onShare;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (playlist.moodEmoji.isNotEmpty) ...[
                  Text(playlist.moodEmoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(playlist.moodLabel, style: AppText.eyebrow),
                ),
              ],
            ),
            if (playlist.tagline.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                playlist.tagline,
                style: AppText.sectionBody.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              playlist.title,
              style: AppText.sectionTitle.copyWith(fontSize: 22),
            ),
            if (playlist.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(playlist.description, style: AppText.sectionBody),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < playlist.links.length; i++)
                  FilledButton(
                    key: Key('listen-$index-$i'),
                    onPressed: () => onOpenLink(playlist.links[i].url),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(88, 44),
                      shape: const StadiumBorder(),
                      textStyle: AppText.button.copyWith(fontSize: 14),
                    ),
                    // Spoken label also names the playlist (LB-5).
                    child: Semantics(
                      label:
                          'Listen on ${playlist.links[i].platform}, ${playlist.title}',
                      excludeSemantics: true,
                      child: Text('Listen on ${playlist.links[i].platform}'),
                    ),
                  ),
                // The Builder gives the button's own context, so its position
                // on screen can be handed to the share sheet (SH-4c).
                Builder(
                  builder: (buttonContext) => OutlinedButton(
                    key: Key('share-$index'),
                    onPressed: () {
                      final box = buttonContext.findRenderObject() as RenderBox;
                      onShare(box.localToGlobal(Offset.zero) & box.size);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.azureDeep,
                      minimumSize: const Size(88, 44),
                      shape: const StadiumBorder(),
                      side: const BorderSide(
                        color: AppColors.azureDeep,
                        width: 1.5,
                      ),
                      textStyle: AppText.button.copyWith(fontSize: 14),
                    ),
                    child: Semantics(
                      label: 'Share ${playlist.title}',
                      excludeSemantics: true,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.ios_share, size: 18),
                          SizedBox(width: 6),
                          Text('Share'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
