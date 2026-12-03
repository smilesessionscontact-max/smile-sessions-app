// Spec: docs/specs/phase-2-playlists.md (PL-1 to PL-7)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/playlist.dart';

import '../helpers/fakes.dart';

void main() {
  test('PL-1 reads every field of a playlist and its links, in order', () {
    final playlists = parsePlaylists(sampleJson);

    expect(playlists.map((p) => p.title),
        ['Daily Driver Vol.1', 'Feel-Good Energy', 'Chill Positivity']);

    final first = playlists.first;
    expect(first.moodKey, 'everyday');
    expect(first.moodLabel, 'Everyday Uplift');
    expect(first.moodEmoji, '🌿');
    expect(first.tagline, 'For background listening');
    expect(first.description,
        'Genre-spanning picks that make positivity the effortless default.');
    expect(first.links.map((l) => l.platform),
        ['Spotify', 'SoundCloud', 'YouTube']);
    expect(first.links.first.url, 'https://open.spotify.com/playlist/example');
  });

  test('PL-2 optional fields are empty when missing', () {
    final playlists = parsePlaylists(
      '{"playlists":[{"title":"T","moodKey":"k","moodLabel":"L"}]}',
    );

    expect(playlists, hasLength(1));
    expect(playlists.first.moodEmoji, '');
    expect(playlists.first.tagline, '');
    expect(playlists.first.description, '');
    expect(playlists.first.links, isEmpty);
  });

  group('PL-3 skips a playlist missing a required field', () {
    for (final missing in ['title', 'moodKey', 'moodLabel']) {
      test('missing $missing', () {
        final fields = {'title': 'T', 'moodKey': 'k', 'moodLabel': 'L'}
          ..remove(missing);
        final bad = fields.entries.map((e) => '"${e.key}":"${e.value}"').join(',');
        final playlists = parsePlaylists(
          '{"playlists":[{$bad},{"title":"Good","moodKey":"g","moodLabel":"G"}]}',
        );

        expect(playlists.map((p) => p.title), ['Good']);
      });
    }
  });

  test('PL-4 skips a link missing its platform or url', () {
    final playlists = parsePlaylists('''
      {"playlists":[{"title":"T","moodKey":"k","moodLabel":"L","links":[
        {"url":"https://no-platform.example"},
        {"platform":"Spotify"},
        {"platform":"YouTube","url":"https://youtu.be/ok"}
      ]}]}''');

    expect(playlists, hasLength(1));
    expect(playlists.first.links, hasLength(1));
    expect(playlists.first.links.first.platform, 'YouTube');
  });

  test('PL-5 text that is not JSON is a failed load', () {
    expect(() => parsePlaylists('<html>not json</html>'),
        throwsA(isA<FormatException>()));
  });

  test('PL-6 JSON without a playlists list is a failed load', () {
    expect(() => parsePlaylists('{"items": []}'),
        throwsA(isA<FormatException>()));
    expect(() => parsePlaylists('{"playlists": "nope"}'),
        throwsA(isA<FormatException>()));
    expect(() => parsePlaylists('[]'), throwsA(isA<FormatException>()));
  });

  test('PL-7 an empty playlists list is valid', () {
    expect(parsePlaylists(emptyJson), isEmpty);
  });
}
