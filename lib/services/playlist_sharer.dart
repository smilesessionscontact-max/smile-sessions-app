import 'dart:ui' show Rect;

import '../models/playlist.dart';
import 'share_launcher.dart';

/// The text shared for [playlist]: its title, its description and every web
/// link, so a friend can open whichever platform they use.
/// Spec: docs/specs/feature-share-button.md (SH-1a to SH-1d).
String shareMessage(Playlist playlist) {
  final description = playlist.description.trim();
  final first = description.isEmpty
      ? '${playlist.title} on Smile Sessions'
      : '${playlist.title} on Smile Sessions: $description';

  final lines = <String>[];
  for (final link in playlist.links) {
    final url = link.url.trim();
    final uri = Uri.tryParse(url);
    final isWebLink = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (isWebLink) lines.add('${link.platform}: $url');
  }

  return lines.isEmpty ? first : '$first\n\n${lines.join('\n')}';
}

/// Shares a playlist through the share sheet.
/// Spec: docs/specs/feature-share-button.md (SH-2a to SH-2c).
class PlaylistSharer {
  PlaylistSharer({required this.launcher});

  final ShareLauncher launcher;

  /// Returns true if the share sheet opened (even if the listener then
  /// cancelled), false if it could not open.
  Future<bool> share(Playlist playlist, {Rect? origin}) async {
    try {
      await launcher.share(
        shareMessage(playlist),
        subject: playlist.title,
        origin: origin,
      );
      return true;
    } on Exception {
      return false;
    }
  }
}
