// Spec: docs/specs/feature-app-content.md (AC-2a to AC-2i)
// Technical Spec: US-5 app-only content; Section 6: tap targets of at least 44px.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/models/playlist.dart';
import 'package:smile_sessions_app/screens/playlist_detail_screen.dart';
import 'package:smile_sessions_app/services/playlist_sharer.dart';

import '../helpers/app_content_fixtures.dart';
import '../helpers/fakes.dart';
import '../helpers/share_fakes.dart';

const couldNotShare = "We couldn't open sharing.";

/// 0: note and tracks. 1: no app content. 2: note only.
Playlist _sample(int i) => parsePlaylists(appContentJson)[i];

Future<void> _pump(
  WidgetTester tester,
  Playlist playlist, {
  FakeUrlLauncher? urls,
  FakeShareLauncher? share,
  Size size = const Size(390, 1600),
  double textScale = 1.0,
  bool opened = false, // true: open it from another page, as the real app does
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  Widget screen() => PlaylistDetailScreen(
        playlist: playlist,
        linkOpener: fakeLinkOpener(launcher: urls),
        sharer: fakeSharer(launcher: share),
      );

  await tester.pumpWidget(
    MaterialApp(home: opened ? const SizedBox() : screen()),
  );
  if (opened) {
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => screen()));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-2a shows the title in the app bar, then the mood, tagline and description',
      (tester) async {
    await _pump(tester, _sample(0), opened: true);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Daily Driver Vol.1'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Everyday Uplift'), findsOneWidget);
    expect(find.text('For background listening'), findsOneWidget);
    expect(
      find.text('Genre-spanning picks that make positivity the effortless default.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-2b shows the curator note under its heading', (tester) async {
    await _pump(tester, _sample(0));

    expect(find.text('From the curator'), findsOneWidget);
    expect(
      find.text('Made for the drive to work: songs that make the day feel lighter.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-2c shows the tracks numbered, with the artist when there is one',
      (tester) async {
    await _pump(tester, _sample(0));

    expect(find.text('Tracklist'), findsOneWidget);
    expect(find.text('1. Good Day - Artist One'), findsOneWidget);
    expect(find.text('2. Sunshine Walk - Artist Two'), findsOneWidget);
    expect(find.text('3. Instrumental Glow'), findsOneWidget);
  });

  testWidgets('AC-2d leaves out a section that has nothing to show', (tester) async {
    // Note only.
    await _pump(tester, _sample(2));
    expect(find.text('From the curator'), findsOneWidget);
    expect(find.text('Tracklist'), findsNothing);

    // Tracks only.
    await _pump(
      tester,
      const Playlist(
        title: 'Tracks Only',
        moodKey: 'a',
        moodLabel: 'A',
        tracks: [PlaylistTrack(title: 'Solo')],
      ),
    );
    expect(find.text('Tracklist'), findsOneWidget);
    expect(find.text('From the curator'), findsNothing);

    // Neither: only the basic details.
    await _pump(tester, _sample(1));
    expect(find.text('From the curator'), findsNothing);
    expect(find.text('Tracklist'), findsNothing);
    expect(find.text('Feel-Good Energy'), findsWidgets);
  });

  testWidgets('AC-2e the Listen and Share buttons work here too', (tester) async {
    final urls = FakeUrlLauncher();
    final share = FakeShareLauncher();
    final playlist = _sample(0);
    await _pump(tester, playlist, urls: urls, share: share);

    await tester.tap(find.byKey(const Key('detail-listen-0')));
    await tester.pumpAndSettle();
    expect(urls.appCalls.single, Uri.parse('https://open.spotify.com/playlist/example'));

    await tester.tap(find.byKey(const Key('detail-share')));
    await tester.pumpAndSettle();
    expect(share.calls, hasLength(1));
    expect(share.calls.single.text, shareMessage(playlist));
    expect(share.calls.single.subject, 'Daily Driver Vol.1');
  });

  testWidgets('AC-2f says so when the share sheet cannot open', (tester) async {
    await _pump(tester, _sample(0), share: FakeShareLauncher(throws: true));

    await tester.tap(find.byKey(const Key('detail-share')));
    await tester.pumpAndSettle();

    expect(find.text(couldNotShare), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-2g both headings are announced as headings', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _sample(0));

    expect(
      tester.getSemantics(find.text('From the curator')),
      isSemantics(isHeader: true, label: 'From the curator'),
    );
    expect(
      tester.getSemantics(find.text('Tracklist')),
      isSemantics(isHeader: true, label: 'Tracklist'),
    );
    handle.dispose();
  });

  testWidgets('AC-2h each track is announced with its number, title and artist',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _sample(0));

    expect(
      tester.getSemantics(find.byKey(const Key('track-0'))),
      isSemantics(label: 'Track 1: Good Day by Artist One'),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('track-2'))),
      isSemantics(label: 'Track 3: Instrumental Glow'),
    );
    handle.dispose();
  });

  testWidgets('AC-2i scrolls without overflow at 200% text on a small landscape phone',
      (tester) async {
    await _pump(
      tester,
      _sample(0),
      size: const Size(667, 375),
      textScale: 2.0,
    );

    final scrollable = find.byType(Scrollable).hitTestable();
    for (var i = 0; i < 4; i++) {
      await tester.drag(scrollable.first, const Offset(0, -1500));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });
}
