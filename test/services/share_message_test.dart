// Spec: docs/specs/feature-share-button.md (SH-1a to SH-1d)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/playlist.dart';
import 'package:smile_sessions_app/services/playlist_sharer.dart';

Playlist _playlist({
  String title = 'Daily Driver Vol.1',
  String description = 'Genre-spanning picks that make positivity the effortless default.',
  List<PlaylistLink> links = const [],
}) {
  return Playlist(
    title: title,
    moodKey: 'everyday',
    moodLabel: 'Everyday Uplift',
    description: description,
    links: links,
  );
}

void main() {
  test('SH-1a has the title, the description and every link in order', () {
    final message = shareMessage(_playlist(links: const [
      PlaylistLink(platform: 'Spotify', url: 'https://open.spotify.com/playlist/example'),
      PlaylistLink(platform: 'SoundCloud', url: 'https://on.soundcloud.com/example'),
      PlaylistLink(platform: 'YouTube', url: 'https://youtu.be/example'),
    ]));

    expect(
      message,
      'Daily Driver Vol.1 on Smile Sessions: '
      'Genre-spanning picks that make positivity the effortless default.\n'
      '\n'
      'Spotify: https://open.spotify.com/playlist/example\n'
      'SoundCloud: https://on.soundcloud.com/example\n'
      'YouTube: https://youtu.be/example',
    );
  });

  test('SH-1b leaves out the colon when there is no description', () {
    final message = shareMessage(_playlist(
      description: '',
      links: const [PlaylistLink(platform: 'Spotify', url: 'https://open.spotify.com/x')],
    ));

    expect(
      message,
      'Daily Driver Vol.1 on Smile Sessions\n'
      '\n'
      'Spotify: https://open.spotify.com/x',
    );
  });

  test('SH-1c only includes web links, and trims spaces around them', () {
    final message = shareMessage(_playlist(
      description: 'Nice.',
      links: const [
        PlaylistLink(platform: 'Spotify', url: '#'),
        PlaylistLink(platform: 'SoundCloud', url: '  https://on.soundcloud.com/ok  '),
        PlaylistLink(platform: 'YouTube', url: 'javascript:alert(1)'),
        PlaylistLink(platform: 'Apple Music', url: 'music://example'),
      ],
    ));

    expect(
      message,
      'Daily Driver Vol.1 on Smile Sessions: Nice.\n'
      '\n'
      'SoundCloud: https://on.soundcloud.com/ok',
    );
  });

  test('SH-1d is only the first line when there are no usable links', () {
    expect(
      shareMessage(_playlist(description: 'Calm.')),
      'Daily Driver Vol.1 on Smile Sessions: Calm.',
    );
    expect(
      shareMessage(_playlist(
        description: 'Calm.',
        links: const [PlaylistLink(platform: 'Spotify', url: '#')],
      )),
      'Daily Driver Vol.1 on Smile Sessions: Calm.',
    );
  });
}
