import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../services/link_opener.dart';
import '../services/playlist_sharer.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/open_link.dart';
import '../widgets/playlist_actions.dart';
import '../widgets/share_playlist.dart';

/// One playlist in full: its details, the curator's note and tracklist (which
/// are only in the app), and the Listen and Share buttons.
/// Spec: docs/specs/feature-app-content.md (AC-2).
class PlaylistDetailScreen extends StatelessWidget {
  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
    required this.linkOpener,
    required this.sharer,
  });

  final Playlist playlist;
  final LinkOpener linkOpener;
  final PlaylistSharer sharer;

  @override
  Widget build(BuildContext context) {
    final tracks = playlist.tracks;
    return Scaffold(
      appBar: AppBar(title: Text(playlist.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (playlist.moodEmoji.isNotEmpty) ...[
                        Text(playlist.moodEmoji,
                            style: const TextStyle(fontSize: 28)),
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
                  if (playlist.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(playlist.description, style: AppText.sectionBody),
                  ],
                  const SizedBox(height: 16),
                  PlaylistActions(
                    playlist: playlist,
                    listenKey: (i) => Key('detail-listen-$i'),
                    shareKey: const Key('detail-share'),
                    onOpenLink: (url) => openLinkOrExplain(context, linkOpener, url),
                    onShare: (origin) =>
                        sharePlaylistOrExplain(context, sharer, playlist, origin),
                  ),
                  if (playlist.curatorNote.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    const _Heading('From the curator'),
                    const SizedBox(height: 8),
                    Text(
                      playlist.curatorNote,
                      key: const Key('curator-note'),
                      style: AppText.sectionBody,
                    ),
                  ],
                  if (tracks.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    const _Heading('Tracklist'),
                    const SizedBox(height: 8),
                    for (var i = 0; i < tracks.length; i++)
                      _TrackRow(number: i + 1, track: tracks[i]),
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

/// A section heading, announced as a heading by screen readers (AC-2g).
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: AppText.sectionTitle.copyWith(fontSize: 20)),
    );
  }
}

/// One numbered track (AC-2c, AC-2h). Keys count from 0: `track-0` is track 1.
class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.number, required this.track});

  final int number;
  final PlaylistTrack track;

  @override
  Widget build(BuildContext context) {
    final hasArtist = track.artist.isNotEmpty;
    final shown = hasArtist
        ? '$number. ${track.title} - ${track.artist}'
        : '$number. ${track.title}';
    final spoken = hasArtist
        ? 'Track $number: ${track.title} by ${track.artist}'
        : 'Track $number: ${track.title}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        key: Key('track-${number - 1}'),
        label: spoken,
        excludeSemantics: true,
        child: Text(shown, style: AppText.sectionBody),
      ),
    );
  }
}
