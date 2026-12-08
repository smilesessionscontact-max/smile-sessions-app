import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'playlist_actions.dart';

/// One playlist on the Discography page, with a listen button per link.
/// Spec: docs/specs/phase-3-discography-socials.md (LB-1 to LB-5).
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({
    super.key,
    required this.playlist,
    required this.index,
    required this.onOpenLink,
    required this.onShare,
    required this.onOpenDetails,
  });

  final Playlist playlist;

  /// Position in the list shown, used in the buttons' keys (`listen-<index>-<n>`).
  final int index;

  final void Function(String url) onOpenLink;

  /// Called with the Share button's on-screen rectangle, so the share sheet can
  /// appear next to it on iPad. Spec: docs/specs/feature-share-button.md.
  final void Function(Rect origin) onShare;

  /// Opens this playlist's detail screen. Spec: docs/specs/feature-app-content.md (AC-3).
  final VoidCallback onOpenDetails;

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
            if (playlist.hasAppContent) ...[
              const SizedBox(height: 8),
              // Opens the playlist detail screen (app-only note and tracklist).
              // Shown only when there is something to see there.
              TextButton(
                key: Key('details-$index'),
                onPressed: onOpenDetails,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.azureDeep,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.only(right: 8),
                  alignment: Alignment.centerLeft,
                  textStyle: AppText.button.copyWith(fontSize: 14),
                ),
                child: Semantics(
                  label: 'See notes and tracklist for ${playlist.title}',
                  excludeSemantics: true,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text('See notes and tracklist')),
                      Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            PlaylistActions(
              playlist: playlist,
              listenKey: (i) => Key('listen-$index-$i'),
              shareKey: Key('share-$index'),
              onOpenLink: onOpenLink,
              onShare: onShare,
            ),
          ],
        ),
      ),
    );
  }
}
