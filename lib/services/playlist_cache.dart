import 'package:shared_preferences/shared_preferences.dart';

/// The saved copy of the playlist file, used when a download fails.
/// It holds playlist content only, never anything about the listener.
abstract interface class PlaylistCache {
  /// The saved text, or null if nothing was saved.
  Future<String?> read();

  /// Replaces the saved text.
  Future<void> write(String json);
}

/// Saves the copy in the phone's preferences storage.
/// Spec: docs/specs/phase-2-playlists.md (CA-1, CA-2).
class SharedPreferencesPlaylistCache implements PlaylistCache {
  static const String _key = 'playlists_cache_v1';

  @override
  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> write(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json);
  }
}
