// Shared fakes for tests: nothing here touches the network or the disk.
import 'dart:async';

import 'package:smile_sessions_app/services/playlist_cache.dart';
import 'package:smile_sessions_app/services/playlist_repository.dart';
import 'package:smile_sessions_app/services/playlist_source.dart';

/// Three playlists, in this order: Daily Driver Vol.1, Feel-Good Energy,
/// Chill Positivity.
const sampleJson = '''
{ "playlists": [
  {
    "title": "Daily Driver Vol.1",
    "moodKey": "everyday",
    "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿",
    "tagline": "For background listening",
    "description": "Genre-spanning picks that make positivity the effortless default.",
    "links": [
      { "platform": "Spotify", "url": "https://open.spotify.com/playlist/example" },
      { "platform": "SoundCloud", "url": "https://on.soundcloud.com/example" },
      { "platform": "YouTube", "url": "https://youtu.be/example" }
    ]
  },
  {
    "title": "Feel-Good Energy",
    "moodKey": "feel-good",
    "moodLabel": "Feel-Good Energy",
    "moodEmoji": "⚡",
    "tagline": "For your main-character energy",
    "description": "Upbeat, modern, and made for your Stories.",
    "links": [ { "platform": "Spotify", "url": "https://open.spotify.com/playlist/two" } ]
  },
  {
    "title": "Chill Positivity",
    "moodKey": "chill",
    "moodLabel": "Chill Positivity",
    "moodEmoji": "🌊",
    "tagline": "For slowing down",
    "description": "Calm, grounding, acoustic-leaning tracks for when you need to exhale.",
    "links": []
  }
] }
''';

/// Same three plus a fourth, "Motivation & Mindset".
const sampleJsonWithFourth = '''
{ "playlists": [
  { "title": "Daily Driver Vol.1", "moodKey": "everyday", "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿", "tagline": "For background listening", "description": "One.", "links": [] },
  { "title": "Feel-Good Energy", "moodKey": "feel-good", "moodLabel": "Feel-Good Energy",
    "moodEmoji": "⚡", "tagline": "For your main-character energy", "description": "Two.", "links": [] },
  { "title": "Chill Positivity", "moodKey": "chill", "moodLabel": "Chill Positivity",
    "moodEmoji": "🌊", "tagline": "For slowing down", "description": "Three.", "links": [] },
  { "title": "Motivation & Mindset", "moodKey": "motivation", "moodLabel": "Motivation & Mindset",
    "moodEmoji": "🔥", "tagline": "For getting your head right", "description": "Four.", "links": [] }
] }
''';

const emptyJson = '{ "playlists": [] }';

/// A playlist with very long text, for layout tests.
final longTextJson = '''
{ "playlists": [
  { "title": "${'A very long playlist title ' * 4}", "moodKey": "long", "moodLabel": "${'Long mood label ' * 3}",
    "moodEmoji": "🌿", "tagline": "${'A long tagline ' * 4}",
    "description": "${'A long description that keeps going. ' * 8}", "links": [] }
] }
''';

/// A source whose answer the test controls.
class FakePlaylistSource implements PlaylistSource {
  FakePlaylistSource({this.body, this.error, this.completer});

  String? body;
  Object? error;

  /// When set, fetch() waits for this to complete (to test the loading state).
  Completer<String>? completer;

  int fetchCount = 0;

  @override
  Future<String> fetch() async {
    fetchCount++;
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    return body!;
  }
}

/// A saved copy kept in memory.
class InMemoryPlaylistCache implements PlaylistCache {
  InMemoryPlaylistCache({this.stored, this.failWrites = false});

  String? stored;
  bool failWrites;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String json) async {
    if (failWrites) throw Exception('disk full');
    stored = json;
  }
}

PlaylistRepository fakeRepository({
  FakePlaylistSource? source,
  InMemoryPlaylistCache? cache,
}) {
  return PlaylistRepository(
    source: source ?? FakePlaylistSource(body: sampleJson),
    cache: cache ?? InMemoryPlaylistCache(),
  );
}
