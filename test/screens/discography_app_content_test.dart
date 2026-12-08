// Spec: docs/specs/feature-app-content.md (AC-3a to AC-3e)
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/app.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';
import 'package:smile_sessions_app/screens/playlist_detail_screen.dart';

import '../helpers/app_content_fixtures.dart';
import '../helpers/fakes.dart';

Finder _details(int card) => find.byKey(Key('details-$card'));

Finder _detailTitle(String title) => find.descendant(
      of: find.byType(AppBar),
      matching: find.text(title),
    );

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(WidgetTester tester) async {
  _tall(tester);
  await tester.pumpWidget(
    MaterialApp(
      home: DiscographyScreen(
        repository: fakeRepository(source: FakePlaylistSource(body: appContentJson)),
        linkOpener: fakeLinkOpener(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-3a only a playlist with app content has a See notes button',
      (tester) async {
    await _pump(tester);

    expect(_details(0), findsOneWidget); // note and tracks
    expect(_details(1), findsNothing); // nothing extra
    expect(_details(2), findsOneWidget); // note only
  });

  testWidgets('AC-3b the button is at least 44 x 44 and announced as a button with its playlist',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    final size = tester.getSize(_details(0));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
    expect(
      tester.getSemantics(_details(0)),
      isSemantics(
        isButton: true,
        label: 'See notes and tracklist for Daily Driver Vol.1',
      ),
    );
    expect(
      find.descendant(of: _details(0), matching: find.text('See notes and tracklist')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets("AC-3c tapping it opens that card's own detail screen", (tester) async {
    await _pump(tester);

    await tester.tap(_details(0));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    expect(_detailTitle('Daily Driver Vol.1'), findsOneWidget);
    await _back(tester);

    await tester.ensureVisible(_details(2)); // scroll down to the third card
    await tester.pumpAndSettle();
    await tester.tap(_details(2));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    expect(_detailTitle('Chill Positivity'), findsOneWidget);
  });

  testWidgets('AC-3d going Back keeps the mood filter', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('mood-chip-chill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('playlist-card-1')), findsNothing);

    await tester.tap(_details(0)); // the only card shown: Chill Positivity
    await tester.pumpAndSettle();
    expect(_detailTitle('Chill Positivity'), findsOneWidget);
    await _back(tester);

    expect(find.byType(PlaylistDetailScreen), findsNothing);
    expect(find.byKey(const Key('playlist-card-0')), findsOneWidget);
    expect(find.byKey(const Key('playlist-card-1')), findsNothing);
  });

  testWidgets('AC-3e in the real app flow, Back returns to the Discography tab',
      (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      SmileSessionsApp(
        repository: fakeRepository(source: FakePlaylistSource(body: appContentJson)),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(stored: 1), // opens on Discography
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(_details(0));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    await _back(tester);

    expect(find.byType(PlaylistDetailScreen), findsNothing);
    expect(find.byType(DiscographyScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byKey(const Key('main-nav'))).selectedIndex,
      1,
    );
  });
}
