import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The Listen buttons (one per link) and the Share button for a playlist.
/// Used on the Discography card and on the playlist detail screen, so both
/// behave the same. Specs: phase-3-discography-socials.md (LB-1 to LB-5) and
/// feature-share-button.md (SH-3, SH-4).
class PlaylistActions extends StatelessWidget {
  const PlaylistActions({
    super.key,
    required this.playlist,
    required this.listenKey,
    required this.shareKey,
    required this.onOpenLink,
    required this.onShare,
  });

  final Playlist playlist;

  /// The key for the Listen button at this position in the playlist's links.
  final Key Function(int linkIndex) listenKey;
  final Key shareKey;

  final void Function(String url) onOpenLink;

  /// Called with the Share button's on-screen rectangle, so the share sheet can
  /// appear next to it on iPad.
  final void Function(Rect origin) onShare;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < playlist.links.length; i++)
          FilledButton(
            key: listenKey(i),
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
              label: 'Listen on ${playlist.links[i].platform}, ${playlist.title}',
              excludeSemantics: true,
              child: Text('Listen on ${playlist.links[i].platform}'),
            ),
          ),
        // The Builder gives the button's own context, so its position on
        // screen can be handed to the share sheet (SH-4c).
        Builder(
          builder: (buttonContext) => OutlinedButton(
            key: shareKey,
            onPressed: () {
              final box = buttonContext.findRenderObject() as RenderBox;
              onShare(box.localToGlobal(Offset.zero) & box.size);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.azureDeep,
              minimumSize: const Size(88, 44),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppColors.azureDeep, width: 1.5),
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
    );
  }
}
