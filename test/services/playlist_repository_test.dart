// Spec: docs/specs/phase-2-playlists.md (RP-1 to RP-7)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/services/playlist_repository.dart';
import 'package:smile_sessions_app/services/playlist_source.dart';

import '../helpers/fakes.dart';

void main() {
  test('RP-1 a good download is returned as fresh and saved', () async {
    final cache = InMemoryPlaylistCache();
    final repo = fakeRepository(
      source: FakePlaylistSource(body: sampleJson),
      cache: cache,
    );

    final result = await repo.load();

    expect(result.fromCache, isFalse);
    expect(result.playlists, hasLength(3));
    expect(cache.stored, sampleJson);
  });

  test('RP-2 a failed download falls back to the saved copy', () async {
    final repo = fakeRepository(
      source: FakePlaylistSource(error: PlaylistLoadException('offline')),
      cache: InMemoryPlaylistCache(stored: sampleJson),
    );

    final result = await repo.load();

    expect(result.fromCache, isTrue);
    expect(result.playlists.map((p) => p.title).first, 'Daily Driver Vol.1');
    expect(result.playlists, hasLength(3));
  });

  test('RP-3 bad JSON falls back to the saved copy and does not replace it',
      () async {
    final cache = InMemoryPlaylistCache(stored: sampleJson);
    final repo = fakeRepository(
      source: FakePlaylistSource(body: '<html>maintenance page</html>'),
      cache: cache,
    );

    final result = await repo.load();

    expect(result.fromCache, isTrue);
    expect(result.playlists, hasLength(3));
    expect(cache.stored, sampleJson);
  });

  test('RP-4 a failed download with nothing saved is a failed load', () async {
    final repo = fakeRepository(
      source: FakePlaylistSource(error: PlaylistLoadException('offline')),
      cache: InMemoryPlaylistCache(),
    );

    await expectLater(repo.load(), throwsA(isA<PlaylistLoadException>()));
  });

  test('RP-5 a failed download with an unreadable saved copy is a failed load',
      () async {
    final repo = fakeRepository(
      source: FakePlaylistSource(error: PlaylistLoadException('offline')),
      cache: InMemoryPlaylistCache(stored: 'garbage'),
    );

    await expectLater(repo.load(), throwsA(isA<PlaylistLoadException>()));
  });

  test('RP-6 a failure to save the copy does not fail the load', () async {
    final repo = fakeRepository(
      source: FakePlaylistSource(body: sampleJson),
      cache: InMemoryPlaylistCache(failWrites: true),
    );

    final result = await repo.load();

    expect(result.fromCache, isFalse);
    expect(result.playlists, hasLength(3));
  });

  test('RP-7 a good download with no playlists is fresh and saved', () async {
    final cache = InMemoryPlaylistCache(stored: sampleJson);
    final repo = fakeRepository(
      source: FakePlaylistSource(body: emptyJson),
      cache: cache,
    );

    final result = await repo.load();

    expect(result.fromCache, isFalse);
    expect(result.playlists, isEmpty);
    expect(cache.stored, emptyJson);
  });
}
