// Spec: docs/specs/feature-share-button.md (SH-2a to SH-2c)
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/playlist.dart';
import 'package:smile_sessions_app/services/playlist_sharer.dart';

import '../helpers/share_fakes.dart';

const _playlist = Playlist(
  title: 'Daily Driver Vol.1',
  moodKey: 'everyday',
  moodLabel: 'Everyday Uplift',
  description: 'Nice.',
  links: [PlaylistLink(platform: 'Spotify', url: 'https://open.spotify.com/x')],
);

void main() {
  test('SH-2a opens the share sheet once with the message, the title and the position',
      () async {
    final launcher = FakeShareLauncher();
    final sharer = PlaylistSharer(launcher: launcher);
    const origin = Rect.fromLTWH(10, 20, 80, 44);

    await sharer.share(_playlist, origin: origin);

    expect(launcher.calls, hasLength(1));
    expect(launcher.calls.single.text, shareMessage(_playlist));
    expect(launcher.calls.single.subject, 'Daily Driver Vol.1');
    expect(launcher.calls.single.origin, origin);
  });

  test('SH-2b says true when the share sheet opened', () async {
    expect(await PlaylistSharer(launcher: FakeShareLauncher()).share(_playlist), isTrue);
  });

  test('SH-2c says false, and does not throw, when the share sheet cannot open',
      () async {
    final sharer = PlaylistSharer(launcher: FakeShareLauncher(throws: true));

    expect(await sharer.share(_playlist), isFalse);
  });
}
