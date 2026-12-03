// Spec: docs/specs/phase-2-playlists.md (CA-1, CA-2)
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smile_sessions_app/services/playlist_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('CA-1 reads nothing when nothing was saved', () async {
    expect(await SharedPreferencesPlaylistCache().read(), isNull);
  });

  test('CA-2 reads back what was saved, and saving again replaces it',
      () async {
    final cache = SharedPreferencesPlaylistCache();

    await cache.write('{"playlists":[]}');
    expect(await cache.read(), '{"playlists":[]}');

    await cache.write('{"playlists":[{"title":"x"}]}');
    expect(await SharedPreferencesPlaylistCache().read(),
        '{"playlists":[{"title":"x"}]}');
  });
}
