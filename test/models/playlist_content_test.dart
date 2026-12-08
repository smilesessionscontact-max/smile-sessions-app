// Spec: docs/specs/feature-app-content.md (AC-1a to AC-1e)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/playlist.dart';

import '../helpers/app_content_fixtures.dart';
import '../helpers/fakes.dart';

String _json(String extraFields) => '''
{ "playlists": [
  { "title": "Daily Driver Vol.1", "moodKey": "everyday", "moodLabel": "Everyday Uplift",
    $extraFields
    "links": [] }
] }
''';

void main() {
  test('AC-1a reads the curator note and the tracks, in order', () {
    final playlists = parsePlaylists(appContentJson);

    final first = playlists[0];
    expect(first.curatorNote,
        'Made for the drive to work: songs that make the day feel lighter.');
    expect(first.tracks.map((t) => t.title),
        ['Good Day', 'Sunshine Walk', 'Instrumental Glow']);
    expect(first.tracks.map((t) => t.artist), ['Artist One', 'Artist Two', '']);
    expect(playlists[2].curatorNote, 'For the moment you finally get to sit down.');
  });

  test('AC-1b a playlist without them has an empty note and no tracks', () {
    for (final playlist in parsePlaylists(sampleJson)) {
      expect(playlist.curatorNote, isEmpty, reason: playlist.title);
      expect(playlist.tracks, isEmpty, reason: playlist.title);
    }
  });

  test('AC-1c skips a track with no title, trims text, and makes the artist optional',
      () {
    final playlist = parsePlaylists(_json('''
      "tracks": [
        { "title": "  Good Day  ", "artist": "  Artist One " },
        { "artist": "No title here" },
        { "title": "   " },
        { "title": "Solo" },
        "not an object",
        5
      ],
    ''')).single;

    expect(playlist.tracks, hasLength(2));
    expect(playlist.tracks[0].title, 'Good Day');
    expect(playlist.tracks[0].artist, 'Artist One');
    expect(playlist.tracks[1].title, 'Solo');
    expect(playlist.tracks[1].artist, '');
  });

  test('AC-1d wrong types are ignored and the playlist still appears', () {
    for (final extra in [
      '"curatorNote": 42, "tracks": "nope",',
      '"curatorNote": ["a"], "tracks": { "title": "x" },',
      '"curatorNote": null, "tracks": null,',
    ]) {
      final playlists = parsePlaylists(_json(extra));

      expect(playlists, hasLength(1), reason: extra);
      expect(playlists.single.curatorNote, isEmpty, reason: extra);
      expect(playlists.single.tracks, isEmpty, reason: extra);
    }
  });

  test('AC-1e has app content when there is a note or at least one track', () {
    final playlists = parsePlaylists(appContentJson);

    expect(playlists[0].hasAppContent, isTrue); // note and tracks
    expect(playlists[1].hasAppContent, isFalse); // neither
    expect(playlists[2].hasAppContent, isTrue); // note only
    expect(
      parsePlaylists(_json('"tracks": [ { "title": "Solo" } ],')).single.hasAppContent,
      isTrue, // tracks only
    );
  });
}
