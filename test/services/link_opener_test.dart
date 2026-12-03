// Spec: docs/specs/phase-3-discography-socials.md (LO-1 to LO-6)
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/services/link_opener.dart';

import '../helpers/fakes.dart';

const spotify = 'https://open.spotify.com/playlist/example';

void main() {
  test('LO-1 tries the streaming app first and stops if it opens', () async {
    final launcher = FakeUrlLauncher(appResult: true);

    final opened = await LinkOpener(launcher: launcher).open(spotify);

    expect(opened, isTrue);
    expect(launcher.appCalls, [Uri.parse(spotify)]);
    expect(launcher.browserCalls, isEmpty);
  });

  test('LO-2 opens Safari when no app opens the link', () async {
    final launcher = FakeUrlLauncher(appResult: false, browserResult: true);

    final opened = await LinkOpener(launcher: launcher).open(spotify);

    expect(opened, isTrue);
    expect(launcher.appCalls, [Uri.parse(spotify)]);
    expect(launcher.browserCalls, [Uri.parse(spotify)]);
  });

  test('LO-3 opens Safari when trying the app throws', () async {
    final launcher = FakeUrlLauncher(appThrows: true, browserResult: true);

    final opened = await LinkOpener(launcher: launcher).open(spotify);

    expect(opened, isTrue);
    expect(launcher.browserCalls, [Uri.parse(spotify)]);
  });

  test('LO-4a reports failure when neither the app nor Safari opens it',
      () async {
    final launcher = FakeUrlLauncher(appResult: false, browserResult: false);

    expect(await LinkOpener(launcher: launcher).open(spotify), isFalse);
  });

  test('LO-4b reports failure when Safari throws', () async {
    final launcher = FakeUrlLauncher(appResult: false, browserThrows: true);

    expect(await LinkOpener(launcher: launcher).open(spotify), isFalse);
  });

  test('LO-5 refuses anything that is not an http or https link', () async {
    const refused = [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'tel:+15555550100',
      'spotify:playlist:abc123',
      '',
      'not a link',
      '/relative/path',
    ];
    for (final text in refused) {
      final launcher = FakeUrlLauncher();

      final opened = await LinkOpener(launcher: launcher).open(text);

      expect(opened, isFalse, reason: text);
      expect(launcher.appCalls, isEmpty, reason: text);
      expect(launcher.browserCalls, isEmpty, reason: text);
    }
  });

  test('LO-6 accepts both http and https links', () async {
    for (final text in ['http://example.com/a', 'https://example.com/b']) {
      final launcher = FakeUrlLauncher();

      expect(await LinkOpener(launcher: launcher).open(text), isTrue,
          reason: text);
      expect(launcher.appCalls, [Uri.parse(text)], reason: text);
    }
  });
}
