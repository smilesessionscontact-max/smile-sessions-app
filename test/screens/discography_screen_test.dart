// Spec: docs/specs/phase-2-playlists.md (DG-1 to DG-12)
// Technical Spec, Section 6: Discography shows playlist cards, with Loading,
// Empty and Error states. Tap targets are at least 44px; vertical and
// horizontal orientation.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';
import 'package:smile_sessions_app/services/playlist_repository.dart';
import 'package:smile_sessions_app/services/playlist_source.dart';

import '../helpers/fakes.dart';

const retryKey = Key('discography-retry');
const cachedNoteKey = Key('discography-cached-note');
const emptyKey = Key('discography-empty');
const errorKey = Key('discography-error');

const errorText =
    "We couldn't load the playlists. Check your connection and try again.";
const cachedNote =
    "Showing saved playlists. We couldn't check for new ones.";
const emptyText = 'No playlists yet. Check back soon.';

/// Tall by default so every card is built without scrolling.
Future<void> _pump(
  WidgetTester tester,
  PlaylistRepository repository, {
  Size size = const Size(390, 1400),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: DiscographyScreen(
        repository: repository,
        linkOpener: fakeLinkOpener(),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Finder _card(int index) => find.byKey(Key('playlist-card-$index'));

Finder _in(Finder card, String text) =>
    find.descendant(of: card, matching: find.text(text));

PlaylistLoadException get _offline => PlaylistLoadException('offline');

void main() {
  group('DiscographyScreen loading', () {
    testWidgets('DG-1 shows a progress indicator while loading',
        (tester) async {
      final completer = Completer<String>();
      final source = FakePlaylistSource(completer: completer);
      await _pump(tester, fakeRepository(source: source), settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(_card(0), findsNothing);

      completer.complete(sampleJson);
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(_card(0), findsOneWidget);
    });

    testWidgets('DG-9 downloads once when the page opens', (tester) async {
      final source = FakePlaylistSource(body: sampleJson);
      await _pump(tester, fakeRepository(source: source));

      expect(source.fetchCount, 1);
    });

    testWidgets('DG-12 screen readers hear "Loading playlists" while loading',
        (tester) async {
      final handle = tester.ensureSemantics();
      final completer = Completer<String>();
      final source = FakePlaylistSource(completer: completer);
      await _pump(tester, fakeRepository(source: source), settle: false);

      expect(find.bySemanticsLabel(RegExp('Loading playlists')), findsOneWidget);

      completer.complete(sampleJson);
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('DiscographyScreen cards', () {
    testWidgets('DG-2 shows a card for each playlist with its details',
        (tester) async {
      await _pump(tester, fakeRepository());

      expect(_card(0), findsOneWidget);
      expect(_card(1), findsOneWidget);
      expect(_card(2), findsOneWidget);
      expect(_card(3), findsNothing);

      expect(_in(_card(0), '🌿'), findsOneWidget);
      expect(_in(_card(0), 'Everyday Uplift'), findsOneWidget);
      expect(_in(_card(0), 'For background listening'), findsOneWidget);
      expect(_in(_card(0), 'Daily Driver Vol.1'), findsOneWidget);
      expect(
        _in(_card(0),
            'Genre-spanning picks that make positivity the effortless default.'),
        findsOneWidget,
      );
      expect(_in(_card(1), 'Feel-Good Energy'), findsWidgets);
      expect(_in(_card(2), 'Chill Positivity'), findsWidgets);
    });

    testWidgets('DG-3 cards are in the same order as the file', (tester) async {
      await _pump(tester, fakeRepository());

      final tops = [
        for (var i = 0; i < 3; i++) tester.getTopLeft(_card(i)).dy,
      ];
      expect(tops[0], lessThan(tops[1]));
      expect(tops[1], lessThan(tops[2]));
    });

    testWidgets('DG-7 notes when the cards come from the saved copy',
        (tester) async {
      final repo = fakeRepository(
        source: FakePlaylistSource(error: _offline),
        cache: InMemoryPlaylistCache(stored: sampleJson),
      );
      await _pump(tester, repo);

      expect(_card(0), findsOneWidget);
      expect(find.byKey(cachedNoteKey), findsOneWidget);
      expect(find.text(cachedNote), findsOneWidget);
    });

    testWidgets('DG-7 does not show the note for fresh playlists',
        (tester) async {
      await _pump(tester, fakeRepository());

      expect(_card(0), findsOneWidget);
      expect(find.byKey(cachedNoteKey), findsNothing);
    });
  });

  group('DiscographyScreen empty and error', () {
    testWidgets('DG-4 says so when there are no playlists', (tester) async {
      await _pump(
        tester,
        fakeRepository(source: FakePlaylistSource(body: emptyJson)),
      );

      expect(find.byKey(emptyKey), findsOneWidget);
      expect(find.text(emptyText), findsOneWidget);
      expect(_card(0), findsNothing);
    });

    testWidgets('DG-5 shows an error with Try again when nothing can be loaded',
        (tester) async {
      await _pump(
        tester,
        fakeRepository(source: FakePlaylistSource(error: _offline)),
      );

      expect(find.byKey(errorKey), findsOneWidget);
      expect(find.text(errorText), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byKey(retryKey), findsOneWidget);
      expect(_card(0), findsNothing);
    });

    testWidgets('DG-6 Try again loads again and shows the cards',
        (tester) async {
      final source = FakePlaylistSource(error: _offline);
      await _pump(tester, fakeRepository(source: source));
      expect(find.byKey(errorKey), findsOneWidget);

      source
        ..error = null
        ..body = sampleJson;
      await tester.tap(find.byKey(retryKey));
      await tester.pumpAndSettle();

      expect(source.fetchCount, 2);
      expect(find.byKey(errorKey), findsNothing);
      expect(_card(0), findsOneWidget);
    });

    testWidgets('DG-10 Try again is at least 44 x 44 to tap', (tester) async {
      await _pump(
        tester,
        fakeRepository(source: FakePlaylistSource(error: _offline)),
      );

      final size = tester.getSize(find.byKey(retryKey));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });
  });

  group('DiscographyScreen pull to refresh', () {
    testWidgets('DG-8 pulling down downloads again and shows new playlists',
        (tester) async {
      final source = FakePlaylistSource(body: sampleJson);
      await _pump(tester, fakeRepository(source: source));
      expect(_card(3), findsNothing);

      source.body = sampleJsonWithFourth;
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(source.fetchCount, 2);
      expect(_card(3), findsOneWidget);
    });

    testWidgets('DG-8 pulling down also works on the empty message',
        (tester) async {
      final source = FakePlaylistSource(body: emptyJson);
      await _pump(tester, fakeRepository(source: source));
      expect(find.byKey(emptyKey), findsOneWidget);

      source.body = sampleJson;
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(source.fetchCount, 2);
      expect(find.byKey(emptyKey), findsNothing);
      expect(_card(0), findsOneWidget);
    });
  });

  group('DiscographyScreen layout', () {
    const screens = <String, Size>{
      'a small portrait phone': Size(375, 667),
      'a large portrait phone': Size(430, 932),
      'a small landscape phone': Size(667, 375),
      'a large landscape phone': Size(932, 430),
    };
    screens.forEach((name, size) {
      testWidgets('DG-11 cards with long text fit on $name', (tester) async {
        final repo = fakeRepository(
          source: FakePlaylistSource(body: longTextJson),
        );
        await _pump(tester, repo, size: size);

        expect(_card(0), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  });
}
