// Spec: docs/specs/phase-3-discography-socials.md
// (DG-13 to DG-18 for the filter chips, LB-1 to LB-5 for the listen buttons)
// Technical Spec: FR-6 filter by mood; US-1 reach the playlist links;
// Section 6: tap targets of at least 44px.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';

import '../helpers/fakes.dart';

const couldNotOpen = "We couldn't open that link.";

/// Tall so every card and chip is built without scrolling.
Future<void> _pump(
  WidgetTester tester, {
  FakePlaylistSource? source,
  FakeUrlLauncher? launcher,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: DiscographyScreen(
        repository: fakeRepository(
          source: source ?? FakePlaylistSource(body: sharedMoodJson),
        ),
        linkOpener: fakeLinkOpener(launcher: launcher),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _chip(String moodKey) => find.byKey(Key('mood-chip-$moodKey'));
Finder _card(int index) => find.byKey(Key('playlist-card-$index'));
Finder _title(String title) => find.text(title);

const chipKeys = ['all', 'everyday', 'feel-good', 'chill'];

void main() {
  group('Mood filter chips', () {
    testWidgets('DG-13 shows All Playlists, then one chip per mood',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);

      for (final key in chipKeys) {
        expect(_chip(key), findsOneWidget, reason: key);
      }
      expect(find.text('All Playlists'), findsOneWidget);
      // First playlist's label and emoji win for a shared mood.
      expect(find.text('🌿 Everyday Uplift'), findsOneWidget);
      expect(find.text('⚡ Feel-Good Energy'), findsOneWidget);
      expect(find.text('🌊 Chill Positivity'), findsOneWidget);
      expect(find.text('🔥 Something Else'), findsNothing);

      final xs = [for (final k in chipKeys) tester.getTopLeft(_chip(k))];
      // Chips read in order (left to right, then top to bottom if they wrap).
      for (var i = 1; i < xs.length; i++) {
        final sameRowAfter = xs[i].dy == xs[i - 1].dy && xs[i].dx > xs[i - 1].dx;
        final nextRow = xs[i].dy > xs[i - 1].dy;
        expect(sameRowAfter || nextRow, isTrue, reason: chipKeys[i]);
      }

      expect(tester.getSemantics(_chip('all')), isSemantics(isSelected: true));
      expect(
          tester.getSemantics(_chip('everyday')), isSemantics(isSelected: false));
      handle.dispose();
    });

    testWidgets('DG-13 shows no chips when there are no playlists',
        (tester) async {
      await _pump(tester, source: FakePlaylistSource(body: emptyJson));

      expect(_chip('all'), findsNothing);
    });

    testWidgets('DG-14 a mood chip shows only that mood and gets selected',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      expect(_card(3), findsOneWidget); // all four to begin with

      await tester.tap(_chip('everyday'));
      await tester.pumpAndSettle();

      expect(_card(0), findsOneWidget);
      expect(_card(1), findsOneWidget);
      expect(_card(2), findsNothing);
      expect(_title('Daily Driver Vol.1'), findsOneWidget);
      expect(_title('Morning Boost'), findsOneWidget);
      expect(_title('Feel-Good Energy'), findsNothing);
      expect(_title('Chill Positivity'), findsNothing);
      expect(tester.getSemantics(_chip('everyday')), isSemantics(isSelected: true));
      expect(tester.getSemantics(_chip('all')), isSemantics(isSelected: false));
      handle.dispose();
    });

    testWidgets('DG-15 All Playlists shows every card again', (tester) async {
      await _pump(tester);
      await tester.tap(_chip('chill'));
      await tester.pumpAndSettle();
      expect(_card(1), findsNothing);

      await tester.tap(_chip('all'));
      await tester.pumpAndSettle();

      expect(_card(0), findsOneWidget);
      expect(_card(1), findsOneWidget);
      expect(_card(2), findsOneWidget);
      expect(_card(3), findsOneWidget);
    });

    testWidgets('DG-16 a refresh that removes the chosen mood resets to All',
        (tester) async {
      final handle = tester.ensureSemantics();
      final source = FakePlaylistSource(body: sharedMoodJson);
      await _pump(tester, source: source);
      await tester.tap(_chip('chill'));
      await tester.pumpAndSettle();
      expect(_card(0), findsOneWidget);
      expect(_card(1), findsNothing);

      source.body = jsonWithoutChill;
      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(_chip('chill'), findsNothing);
      expect(tester.getSemantics(_chip('all')), isSemantics(isSelected: true));
      expect(_card(0), findsOneWidget);
      expect(_card(1), findsOneWidget);
      expect(_card(2), findsNothing);
      handle.dispose();
    });

    testWidgets('DG-17 each chip is at least 44 x 44 to tap', (tester) async {
      await _pump(tester);

      for (final key in chipKeys) {
        final size = tester.getSize(_chip(key));
        expect(size.width, greaterThanOrEqualTo(44), reason: key);
        expect(size.height, greaterThanOrEqualTo(44), reason: key);
      }
    });

    testWidgets('DG-18 chips are announced as buttons with their label',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);

      const labels = {
        'all': 'All Playlists',
        'everyday': 'Everyday Uplift',
        'feel-good': 'Feel-Good Energy',
        'chill': 'Chill Positivity',
      };
      labels.forEach((key, label) {
        final node = tester.getSemantics(_chip(key));
        expect(node, isSemantics(isButton: true), reason: key);
        expect(node.label, contains(label), reason: key);
      });
      handle.dispose();
    });
  });

  group('Listen buttons', () {
    testWidgets('LB-1 shows one button per link, in order', (tester) async {
      await _pump(tester, source: FakePlaylistSource(body: sampleJson));

      // Card 0 has Spotify, SoundCloud, YouTube; card 1 has Spotify; card 2 none.
      final labels0 = ['Listen on Spotify', 'Listen on SoundCloud', 'Listen on YouTube'];
      for (var i = 0; i < labels0.length; i++) {
        final button = find.byKey(Key('listen-0-$i'));
        expect(button, findsOneWidget, reason: labels0[i]);
        expect(find.descendant(of: button, matching: find.text(labels0[i])),
            findsOneWidget);
      }
      final tops = [
        for (var i = 0; i < 3; i++)
          tester.getTopLeft(find.byKey(Key('listen-0-$i')))
      ];
      for (var i = 1; i < tops.length; i++) {
        final after = tops[i].dy > tops[i - 1].dy ||
            (tops[i].dy == tops[i - 1].dy && tops[i].dx > tops[i - 1].dx);
        expect(after, isTrue, reason: 'button $i comes after button ${i - 1}');
      }
      expect(find.byKey(const Key('listen-0-3')), findsNothing);

      expect(find.byKey(const Key('listen-1-0')), findsOneWidget);
      expect(find.byKey(const Key('listen-1-1')), findsNothing);
      expect(find.byKey(const Key('listen-2-0')), findsNothing);
    });

    testWidgets("LB-2 tapping a button opens that link's address",
        (tester) async {
      final launcher = FakeUrlLauncher();
      await _pump(
        tester,
        source: FakePlaylistSource(body: sampleJson),
        launcher: launcher,
      );

      await tester.tap(find.byKey(const Key('listen-0-0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('listen-0-2')));
      await tester.pump();

      expect(launcher.appCalls, [
        Uri.parse('https://open.spotify.com/playlist/example'),
        Uri.parse('https://youtu.be/example'),
      ]);
    });

    testWidgets('LB-3 says so when the link cannot be opened', (tester) async {
      final launcher = FakeUrlLauncher(appResult: false, browserResult: false);
      await _pump(
        tester,
        source: FakePlaylistSource(body: sampleJson),
        launcher: launcher,
      );
      expect(find.text(couldNotOpen), findsNothing);

      await tester.tap(find.byKey(const Key('listen-0-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(couldNotOpen), findsOneWidget);
    });

    testWidgets('LB-4 each listen button is at least 44 x 44 to tap',
        (tester) async {
      await _pump(tester, source: FakePlaylistSource(body: sampleJson));

      for (final key in ['listen-0-0', 'listen-0-1', 'listen-0-2', 'listen-1-0']) {
        final size = tester.getSize(find.byKey(Key(key)));
        expect(size.width, greaterThanOrEqualTo(44), reason: key);
        expect(size.height, greaterThanOrEqualTo(44), reason: key);
      }
    });

    testWidgets('LB-5 listen buttons are announced as buttons with their label',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, source: FakePlaylistSource(body: sampleJson));

      // The spoken label also names the playlist, so playlists can be told apart.
      const labels = [
        'Listen on Spotify, Daily Driver Vol.1',
        'Listen on SoundCloud, Daily Driver Vol.1',
        'Listen on YouTube, Daily Driver Vol.1',
      ];
      for (var i = 0; i < labels.length; i++) {
        expect(
          tester.getSemantics(find.byKey(Key('listen-0-$i'))),
          isSemantics(isButton: true, label: labels[i]),
          reason: labels[i],
        );
      }
      handle.dispose();
    });
  });
}
