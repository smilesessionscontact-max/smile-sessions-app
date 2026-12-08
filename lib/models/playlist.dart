import 'dart:convert';

/// One listen button (for example Spotify) on a playlist.
class PlaylistLink {
  const PlaylistLink({required this.platform, required this.url});

  final String platform;
  final String url;
}

/// One song in a playlist's tracklist (shown only in the app).
class PlaylistTrack {
  const PlaylistTrack({required this.title, this.artist = ''});

  final String title;
  final String artist;
}

/// A playlist, with the same fields as the website's playlist list, plus the
/// app-only curator note and tracklist.
/// Spec: docs/specs/feature-app-content.md (AC-1).
class Playlist {
  const Playlist({
    required this.title,
    required this.moodKey,
    required this.moodLabel,
    this.moodEmoji = '',
    this.tagline = '',
    this.description = '',
    this.links = const [],
    this.curatorNote = '',
    this.tracks = const [],
  });

  final String title;
  final String moodKey;
  final String moodLabel;
  final String moodEmoji;
  final String tagline;
  final String description;
  final List<PlaylistLink> links;

  /// A short note from the curator. Empty when there is none.
  final String curatorNote;
  final List<PlaylistTrack> tracks;

  /// True when there is a note or at least one track to show.
  bool get hasAppContent => curatorNote.isNotEmpty || tracks.isNotEmpty;
}

/// Reads the playlist file. Spec: docs/specs/phase-2-playlists.md (PL-1 to PL-7).
///
/// Throws [FormatException] when the text is not JSON or has no `playlists` list.
/// A playlist missing its title, moodKey or moodLabel is skipped, and so is a
/// link missing its platform or url, so one typo in the file does not hide
/// every playlist.
List<Playlist> parsePlaylists(String json) {
  final Object? decoded = jsonDecode(json);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object with a "playlists" list.');
  }
  final Object? list = decoded['playlists'];
  if (list is! List<dynamic>) {
    throw const FormatException('The file has no "playlists" list.');
  }

  final playlists = <Playlist>[];
  for (final item in list) {
    if (item is! Map<String, dynamic>) continue;
    final title = _required(item['title']);
    final moodKey = _required(item['moodKey']);
    final moodLabel = _required(item['moodLabel']);
    if (title == null || moodKey == null || moodLabel == null) continue;

    playlists.add(
      Playlist(
        title: title,
        moodKey: moodKey,
        moodLabel: moodLabel,
        moodEmoji: _optional(item['moodEmoji']),
        tagline: _optional(item['tagline']),
        description: _optional(item['description']),
        links: _links(item['links']),
        curatorNote: _optional(item['curatorNote']),
        tracks: _tracks(item['tracks']),
      ),
    );
  }
  return playlists;
}

List<PlaylistLink> _links(Object? raw) {
  if (raw is! List<dynamic>) return const [];
  final links = <PlaylistLink>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) continue;
    final platform = _required(item['platform']);
    final url = _required(item['url']);
    if (platform == null || url == null) continue;
    links.add(PlaylistLink(platform: platform, url: url));
  }
  return links;
}

List<PlaylistTrack> _tracks(Object? raw) {
  if (raw is! List<dynamic>) return const [];
  final tracks = <PlaylistTrack>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) continue;
    final title = _required(item['title']);
    if (title == null) continue;
    tracks.add(PlaylistTrack(title: title, artist: _optional(item['artist'])));
  }
  return tracks;
}

/// Text that must be present: a non-empty string, otherwise null.
String? _required(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Text that may be missing: a string, otherwise empty.
String _optional(Object? value) => value is String ? value.trim() : '';
