import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/playlist.dart';
import '../services/playlist_sharer.dart';

const String couldNotShareText = "We couldn't open sharing.";

/// Shares [playlist] and, if the share sheet could not open, tells the user.
Future<void> sharePlaylistOrExplain(
  BuildContext context,
  PlaylistSharer sharer,
  Playlist playlist,
  Rect? origin,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final shared = await sharer.share(playlist, origin: origin);
  if (!shared) {
    messenger.showSnackBar(const SnackBar(content: Text(couldNotShareText)));
  }
}
