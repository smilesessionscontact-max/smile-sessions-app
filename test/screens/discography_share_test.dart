// Spec: docs/specs/feature-share-button.md (SH-3 to SH-6)
// Technical Spec: US-4 share through the iOS share sheet; Section 6: tap
// targets of at least 44px.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/app.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/share_fakes.dart';

const couldNotShare = "We couldn't open sharing.";

const dailyDriverMessage =
    'Daily Driver Vol.1 on Smile Sessions: '
    'Genre-spanning picks that make positivity the effortless default.\n'
    '\n'
    'Spotify: https://open.spotify.com/playlist/example\n'
    'SoundCloud: https://on.soundcloud.com/example\n'
    'YouTube: https://youtu.be/example';

const feelGoodMessage =
    'Feel-Good Energy on Smile Sessions: Upbeat, modern, and made for your Stories.\n'
    '\n'
    'Spotify: https://open.spotify.com/playlist/two';

Finder _share(int card) => find.byKey(Key('share-$card'));

/// Tall so every card is built without scrolling.
Future<void> _pump(
  WidgetTester tester, {
  FakeShareLauncher? shareLauncher,
  FakeUrlLauncher? urlLauncher,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: DiscographyScreen(
        repository: fakeRepository(source: FakePlaylistSource(body: sampleJson)),
        linkOpener: fakeLinkOpener(launcher: urlLauncher),
        sharer: fakeSharer(launcher: shareLauncher),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Share button', () {
    testWidgets('SH-3a every card has a Share button, even one with no links',
        (tester) async {
      await _pump(tester);

      // sampleJson has three playlists; the third has no listen links.
      for (var i = 0; i < 3; i++) {
        expect(_share(i), findsOneWidget, reason: 'card $i');
      }
      expect(_share(3), findsNothing);
    });

    testWidgets('SH-3b is at least 44 x 44 and announced as a button with its playlist',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);

      final size = tester.getSize(_share(0));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      expect(
        tester.getSemantics(_share(0)),
        isSemantics(isButton: true, label: 'Share Daily Driver Vol.1'),
      );
      handle.dispose();
    });

    testWidgets('SH-3c shows the word Share', (tester) async {
      await _pump(tester);

      expect(
        find.descendant(of: _share(0), matching: find.text('Share')),
        findsOneWidget,
      );
    });

    testWidgets('SH-4a tapping Share shares that playlist', (tester) async {
      final launcher = FakeShareLauncher();
      await _pump(tester, shareLauncher: launcher);

      await tester.tap(_share(0));
      await tester.pumpAndSettle();

      expect(launcher.calls, hasLength(1));
      expect(launcher.calls.single.text, dailyDriverMessage);
      expect(launcher.calls.single.subject, 'Daily Driver Vol.1');
    });

    testWidgets('SH-4b each card shares its own playlist and opens no link',
        (tester) async {
      final launcher = FakeShareLauncher();
      final urls = FakeUrlLauncher();
      await _pump(tester, shareLauncher: launcher, urlLauncher: urls);

      await tester.tap(_share(1));
      await tester.pumpAndSettle();

      expect(launcher.calls, hasLength(1));
      expect(launcher.calls.single.text, feelGoodMessage);
      expect(urls.appCalls, isEmpty);
      expect(urls.browserCalls, isEmpty);
    });

    testWidgets("SH-4c passes the Share button's own position to the share sheet",
        (tester) async {
      final launcher = FakeShareLauncher();
      await _pump(tester, shareLauncher: launcher);

      await tester.tap(_share(1));
      await tester.pumpAndSettle();

      expect(launcher.calls.single.origin, tester.getRect(_share(1)));
    });

    testWidgets('SH-4d with a mood filter on, the first visible card shares itself',
        (tester) async {
      final launcher = FakeShareLauncher();
      await _pump(tester, shareLauncher: launcher);

      await tester.tap(find.byKey(const Key('mood-chip-feel-good')));
      await tester.pumpAndSettle();
      await tester.tap(_share(0));
      await tester.pumpAndSettle();

      expect(launcher.calls.single.text, feelGoodMessage);
    });

    testWidgets('SH-5a says so when the share sheet cannot open', (tester) async {
      await _pump(tester, shareLauncher: FakeShareLauncher(throws: true));

      await tester.tap(_share(0));
      await tester.pumpAndSettle();

      expect(find.text(couldNotShare), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SH-5b shows no message after a successful share', (tester) async {
      await _pump(tester);

      await tester.tap(_share(0));
      await tester.pumpAndSettle();

      expect(find.text(couldNotShare), findsNothing);
    });
  });

  testWidgets('SH-6 works in the real app flow', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final launcher = FakeShareLauncher();

    await tester.pumpWidget(
      SmileSessionsApp(
        repository: fakeRepository(source: FakePlaylistSource(body: sampleJson)),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(stored: 1), // opens on Discography
        sharer: fakeSharer(launcher: launcher),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(_share(0));
    await tester.pumpAndSettle();

    expect(launcher.calls, hasLength(1));
    expect(launcher.calls.single.text, dailyDriverMessage);
  });
}
