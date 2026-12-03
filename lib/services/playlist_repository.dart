import '../models/playlist.dart';
import 'playlist_cache.dart';
import 'playlist_source.dart';

/// The playlists, and whether they came from the saved copy.
class PlaylistLoadResult {
  const PlaylistLoadResult({required this.playlists, required this.fromCache});

  final List<Playlist> playlists;

  /// True when the download failed and the saved copy was used instead.
  final bool fromCache;
}

/// Loads playlists: download first, saved copy if that fails.
/// Spec: docs/specs/phase-2-playlists.md (RP-1 to RP-7).
class PlaylistRepository {
  PlaylistRepository({required this.source, required this.cache});

  final PlaylistSource source;
  final PlaylistCache cache;

  /// Throws [PlaylistLoadException] if there is neither a good download nor a
  /// usable saved copy.
  Future<PlaylistLoadResult> load() async {
    String reason;
    try {
      final text = await source.fetch();
      final playlists = parsePlaylists(text); // bad text is never saved
      try {
        await cache.write(text);
      } on Exception {
        // Failing to save must not hide playlists we already have.
      }
      return PlaylistLoadResult(playlists: playlists, fromCache: false);
    } on Exception catch (e) {
      reason = e.toString();
    }

    try {
      final saved = await cache.read();
      if (saved != null) {
        return PlaylistLoadResult(
          playlists: parsePlaylists(saved),
          fromCache: true,
        );
      }
    } on Exception {
      // An unreadable saved copy is the same as having none.
    }

    throw PlaylistLoadException(
      'No playlists could be loaded and nothing is saved. ($reason)',
    );
  }
}
