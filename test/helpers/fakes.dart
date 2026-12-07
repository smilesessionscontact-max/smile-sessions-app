// Shared fakes for tests: nothing here touches the network or the disk.
import 'dart:async';

import 'package:smile_sessions_app/services/last_page_store.dart';
import 'package:smile_sessions_app/services/link_opener.dart';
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

/// Four playlists where two share a mood. Moods in order: everyday, feel-good, chill.
/// Titles: Daily Driver Vol.1, Feel-Good Energy, Morning Boost, Chill Positivity.
/// "Morning Boost" has the same moodKey as the first playlist but a different
/// label and emoji, so the first playlist's label must win.
const sharedMoodJson = '''
{ "playlists": [
  { "title": "Daily Driver Vol.1", "moodKey": "everyday", "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿", "tagline": "For background listening", "description": "One.", "links": [] },
  { "title": "Feel-Good Energy", "moodKey": "feel-good", "moodLabel": "Feel-Good Energy",
    "moodEmoji": "⚡", "tagline": "For your main-character energy", "description": "Two.", "links": [] },
  { "title": "Morning Boost", "moodKey": "everyday", "moodLabel": "Something Else",
    "moodEmoji": "🔥", "tagline": "For starting the day", "description": "Three.", "links": [] },
  { "title": "Chill Positivity", "moodKey": "chill", "moodLabel": "Chill Positivity",
    "moodEmoji": "🌊", "tagline": "For slowing down", "description": "Four.", "links": [] }
] }
''';

/// Only the everyday and feel-good moods (no chill).
const jsonWithoutChill = '''
{ "playlists": [
  { "title": "Daily Driver Vol.1", "moodKey": "everyday", "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿", "tagline": "For background listening", "description": "One.", "links": [] },
  { "title": "Feel-Good Energy", "moodKey": "feel-good", "moodLabel": "Feel-Good Energy",
    "moodEmoji": "⚡", "tagline": "For your main-character energy", "description": "Two.", "links": [] }
] }
''';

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

/// A launcher that records what it was asked to open and answers as told.
class FakeUrlLauncher implements UrlLauncher {
  FakeUrlLauncher({
    this.appResult = true,
    this.appThrows = false,
    this.browserResult = true,
    this.browserThrows = false,
  });

  bool appResult;
  bool appThrows;
  bool browserResult;
  bool browserThrows;

  final List<Uri> appCalls = [];
  final List<Uri> browserCalls = [];

  @override
  Future<bool> launchInApp(Uri url) async {
    appCalls.add(url);
    if (appThrows) throw Exception('no app can open this');
    return appResult;
  }

  @override
  Future<bool> launchInBrowser(Uri url) async {
    browserCalls.add(url);
    if (browserThrows) throw Exception('browser failed');
    return browserResult;
  }
}

LinkOpener fakeLinkOpener({FakeUrlLauncher? launcher}) {
  return LinkOpener(launcher: launcher ?? FakeUrlLauncher());
}

/// The saved page kept in memory.
class InMemoryLastPageStore implements LastPageStore {
  InMemoryLastPageStore({
    this.stored,
    this.failReads = false,
    this.failWrites = false,
  });

  int? stored;
  bool failReads;
  bool failWrites;

  @override
  Future<int?> read() async {
    if (failReads) throw Exception('cannot read');
    return stored;
  }

  @override
  Future<void> write(int index) async {
    if (failWrites) throw Exception('cannot write');
    stored = index;
  }
}
