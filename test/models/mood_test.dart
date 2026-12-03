// Spec: docs/specs/phase-3-discography-socials.md (MF-1 to MF-6)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/mood.dart';
import 'package:smile_sessions_app/models/playlist.dart';

import '../helpers/fakes.dart';

void main() {
  final playlists = parsePlaylists(sharedMoodJson);

  test('MF-1 lists each mood once, in order of first appearance', () {
    expect(moodsOf(playlists).map((m) => m.key),
        ['everyday', 'feel-good', 'chill']);
  });

  test('MF-2 has no moods when there are no playlists', () {
    expect(moodsOf(const []), isEmpty);
  });

  test("MF-3 takes a mood's label and emoji from its first playlist", () {
    final everyday = moodsOf(playlists).first;

    expect(everyday.label, 'Everyday Uplift');
    expect(everyday.emoji, '🌿');
  });

  test('MF-4 filtering with no mood chosen returns every playlist in order',
      () {
    expect(filterByMood(playlists, null).map((p) => p.title), [
      'Daily Driver Vol.1',
      'Feel-Good Energy',
      'Morning Boost',
      'Chill Positivity',
    ]);
  });

  test('MF-5 filtering by a mood returns only its playlists, in order', () {
    expect(filterByMood(playlists, 'everyday').map((p) => p.title),
        ['Daily Driver Vol.1', 'Morning Boost']);
    expect(filterByMood(playlists, 'chill').map((p) => p.title),
        ['Chill Positivity']);
  });

  test('MF-6 filtering by a mood nobody has returns nothing', () {
    expect(filterByMood(playlists, 'does-not-exist'), isEmpty);
  });
}
