import 'package:flutter/widgets.dart';

import '../models/playlist.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// One playlist on the Discography page. Listen buttons come in Phase 3.
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({super.key, required this.playlist});

  final Playlist playlist;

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
          ],
        ),
      ),
    );
  }
}
