// Spec references (Technical Spec):
//  - Section 6, UX and screens: Home introduces Smile Sessions (what it is)
//    and gives navigation to the discography and socials pages.
//  - Section 6, Primary flow: the user can go to the Discography and Socials
//    pages from Home. (Going back is covered in main_shell_test.dart: Home
//    no longer navigates by itself, it asks the bottom-bar shell to switch tab.
//    See docs/specs/phase-1-navigation.md.)
//  - Section 6, Mobile behavior: tap targets at least 44px; vertical and
//    horizontal orientation.
//  - Section 3, Accessibility: buttons usable with a screen reader.
// Copy text comes from the Smile Sessions website landing page.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/home_screen.dart';

const seePlaylists = Key('home-see-playlists');
const followAlong = Key('home-follow-along');
const browseDiscography = Key('home-browse-discography');

/// Button label on screen -> the key the screen puts on that button.
const buttons = <String, Key>{
  'See the Playlists': seePlaylists,
  'Follow Along': followAlong,
  'Browse the Discography': browseDiscography,
};

Future<void> _pumpHome(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  VoidCallback? onOpenDiscography,
  VoidCallback? onOpenSocials,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        onOpenDiscography: onOpenDiscography ?? () {},
        onOpenSocials: onOpenSocials ?? () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  group('HomeScreen content', () {
    testWidgets('HM-1 introduces Smile Sessions', (tester) async {
      await _pumpHome(tester);

      expect(find.text('What You Listen to Matters'), findsOneWidget);

      final headline = tester.widget<Text>(find.byKey(const Key('home-headline')));
      expect(
        headline.textSpan!.toPlainText(),
        'Music that sounds good and does you good.',
      );

      expect(
        find.text(
          'Smile Sessions is an all in one uplifting platform. '
          'Curating the same energy you love, minus the messages that drag you down.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('HM-2 explains what Smile Sessions is about', (tester) async {
      await _pumpHome(tester);

      expect(find.text("What we're about"), findsOneWidget);
      expect(
        find.text('Modern music, curated for how it makes you feel'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Smile Sessions is a space to find music that carries a positive and '
          "uplifting message. No lectures - just good music that's good for you.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('HM-3 shows the Smile Sessions logo', (tester) async {
      await _pumpHome(tester);
      expect(find.byKey(const Key('home-logo')), findsOneWidget);
    });

    testWidgets('HM-4 shows all three navigation buttons', (tester) async {
      await _pumpHome(tester);
      buttons.forEach((label, key) {
        expect(find.byKey(key), findsOneWidget, reason: label);
        expect(find.text(label), findsOneWidget, reason: label);
      });
    });
  });

  group('HomeScreen navigation', () {
    // Home asks its parent to switch tab; main_shell_test.dart (NV-4) checks
    // that the tab really changes.
    for (final label in ['See the Playlists', 'Browse the Discography']) {
      testWidgets('HM-5 "$label" asks to open the Discography tab',
          (tester) async {
        var discography = 0;
        var socials = 0;
        await _pumpHome(
          tester,
          onOpenDiscography: () => discography++,
          onOpenSocials: () => socials++,
        );
        await _tap(tester, buttons[label]!);

        expect(discography, 1);
        expect(socials, 0);
      });
    }

    testWidgets('HM-6 "Follow Along" asks to open the Socials tab',
        (tester) async {
      var discography = 0;
      var socials = 0;
      await _pumpHome(
        tester,
        onOpenDiscography: () => discography++,
        onOpenSocials: () => socials++,
      );
      await _tap(tester, followAlong);

      expect(socials, 1);
      expect(discography, 0);
    });
  });

  group('HomeScreen accessibility and layout', () {
    buttons.forEach((label, key) {
      testWidgets('HM-9 "$label" is at least 44 x 44 to tap', (tester) async {
        await _pumpHome(tester);
        await tester.ensureVisible(find.byKey(key));
        await tester.pumpAndSettle();

        final size = tester.getSize(find.byKey(key));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      });
    });

    testWidgets('HM-10 buttons are announced as buttons with their label',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHome(tester);

      for (final entry in buttons.entries) {
        await tester.ensureVisible(find.byKey(entry.value));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.byKey(entry.value)),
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
      testWidgets('HM-11 fits without overflow on $name', (tester) async {
        await _pumpHome(tester, size: size);
        expect(tester.takeException(), isNull);
      });
    });
  });
}
