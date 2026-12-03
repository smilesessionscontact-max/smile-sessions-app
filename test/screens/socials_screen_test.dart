// Spec: docs/specs/phase-3-discography-socials.md (SO-1 to SO-6)
// Technical Spec, Section 6: Socials has profile link buttons for Instagram,
// Spotify, SoundCloud and YouTube. US-2: reach the socials page and profile links.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/socials_screen.dart';

import '../helpers/fakes.dart';

const couldNotOpen = "We couldn't open that link.";

/// Platform label -> (button key, profile address). Order is the order on screen.
const profiles = <String, (String, String)>{
  'Instagram': ('social-instagram', 'https://www.instagram.com/smilesessions_/'),
  'Spotify': (
    'social-spotify',
    'https://open.spotify.com/user/31wrzriqke3miyyn7vfdsmvzh7wi?si=06ce93ee57344489',
  ),
  'SoundCloud': ('social-soundcloud', 'https://soundcloud.com/smilesessions'),
  'YouTube': ('social-youtube', 'https://www.youtube.com/@Smile_Sessions'),
};

Future<void> _pump(
  WidgetTester tester, {
  FakeUrlLauncher? launcher,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: SocialsScreen(linkOpener: fakeLinkOpener(launcher: launcher)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

void main() {
  testWidgets('SO-1 shows Instagram, Spotify, SoundCloud and YouTube in order',
      (tester) async {
    await _pump(tester);

    double? previousTop;
    profiles.forEach((label, data) {
      final button = find.byKey(Key(data.$1));
      expect(button, findsOneWidget, reason: label);
      expect(find.descendant(of: button, matching: find.text(label)),
          findsOneWidget,
          reason: label);
      final top = tester.getTopLeft(button).dy;
      if (previousTop != null) expect(top, greaterThan(previousTop!));
      previousTop = top;
    });
  });

  profiles.forEach((label, data) {
    testWidgets('SO-2 $label opens its profile address', (tester) async {
      final launcher = FakeUrlLauncher();
      await _pump(tester, launcher: launcher);

      await _tap(tester, data.$1);

      expect(launcher.appCalls, [Uri.parse(data.$2)]);
    });
  });

  testWidgets('SO-3 says so when a link cannot be opened', (tester) async {
    final launcher = FakeUrlLauncher(appResult: false, browserResult: false);
    await _pump(tester, launcher: launcher);
    expect(find.text(couldNotOpen), findsNothing);

    await _tap(tester, 'social-instagram');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(couldNotOpen), findsOneWidget);
  });

  testWidgets('SO-4 each button is at least 44 x 44 to tap', (tester) async {
    await _pump(tester);

    profiles.forEach((label, data) {
      final size = tester.getSize(find.byKey(Key(data.$1)));
      expect(size.width, greaterThanOrEqualTo(44), reason: label);
      expect(size.height, greaterThanOrEqualTo(44), reason: label);
    });
  });

  testWidgets('SO-5 buttons are announced as buttons with their label',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    for (final entry in profiles.entries) {
      await tester.ensureVisible(find.byKey(Key(entry.value.$1)));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(Key(entry.value.$1))),
        isSemantics(isButton: true, label: entry.key),
        reason: entry.key,
      );
    }
    handle.dispose();
  });

  const screens = <String, Size>{
    'a small portrait phone': Size(375, 667),
    'a large portrait phone': Size(430, 932),
    'a small landscape phone': Size(667, 375),
    'a large landscape phone': Size(932, 430),
  };
  screens.forEach((name, size) {
    testWidgets('SO-6 fits without layout errors on $name', (tester) async {
      await _pump(tester, size: size);

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('social-instagram')), findsOneWidget);
    });
  });
}
