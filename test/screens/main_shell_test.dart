// Spec: docs/specs/phase-1-navigation.md (NV-1 to NV-10)
// Technical Spec, Section 6, Mobile behavior: thumb-zone ergonomics, tap
// targets of at least 44px, vertical and horizontal orientation, and page
// changes in well under a second.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';
import 'package:smile_sessions_app/screens/home_screen.dart';
import 'package:smile_sessions_app/screens/main_shell.dart';
import 'package:smile_sessions_app/screens/socials_screen.dart';

import '../helpers/fakes.dart';

const navKey = Key('main-nav');
const tabLabels = <String>['Home', 'Discography', 'Socials'];

/// Tab label -> the page it shows.
final pages = <String, Finder>{
  'Home': find.byType(HomeScreen),
  'Discography': find.byType(DiscographyScreen),
  'Socials': find.byType(SocialsScreen),
};

Future<void> _pumpShell(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  int initialIndex = 0,
  ValueChanged<int>? onTabChanged,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: MainShell(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
        initialIndex: initialIndex,
        onTabChanged: onTabChanged,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _navBar() => find.byKey(navKey);

Finder _tab(String label) =>
    find.descendant(of: _navBar(), matching: find.text(label));

Finder _destinations() => find.descendant(
      of: _navBar(),
      matching: find.byType(NavigationDestination),
    );

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(_tab(label));
  await tester.pumpAndSettle();
}

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(_navBar()).selectedIndex;

/// Only the page for [label] is shown; the other two are hidden.
void _expectOnlyPage(String label) {
  pages.forEach((name, finder) {
    expect(finder, name == label ? findsOneWidget : findsNothing, reason: name);
  });
}

void main() {
  group('MainShell tabs', () {
    testWidgets('NV-1 shows Home, Discography and Socials tabs in order',
        (tester) async {
      await _pumpShell(tester);

      expect(_navBar(), findsOneWidget);
      expect(_destinations(), findsNWidgets(3));
      for (final label in tabLabels) {
        expect(_tab(label), findsOneWidget, reason: label);
      }
      // Left to right order.
      final xs = [for (final l in tabLabels) tester.getCenter(_tab(l)).dx];
      expect(xs[0], lessThan(xs[1]));
      expect(xs[1], lessThan(xs[2]));
    });

    testWidgets('NV-2 starts on Home with the Home tab selected',
        (tester) async {
      await _pumpShell(tester);

      expect(_selectedIndex(tester), 0);
      _expectOnlyPage('Home');
    });

    for (final label in ['Discography', 'Socials']) {
      testWidgets('NV-3 tapping $label shows that page', (tester) async {
        await _pumpShell(tester);
        await _openTab(tester, label);

        expect(_selectedIndex(tester), tabLabels.indexOf(label));
        _expectOnlyPage(label);
      });
    }

    testWidgets('NV-3 tapping Home returns to Home', (tester) async {
      await _pumpShell(tester);
      await _openTab(tester, 'Discography');
      await _openTab(tester, 'Home');

      expect(_selectedIndex(tester), 0);
      _expectOnlyPage('Home');

      await _openTab(tester, 'Socials');
      await _openTab(tester, 'Home');

      expect(_selectedIndex(tester), 0);
      _expectOnlyPage('Home');
    });
  });

  group('MainShell with Home buttons', () {
    const buttonToTab = <String, String>{
      'home-see-playlists': 'Discography',
      'home-browse-discography': 'Discography',
      'home-follow-along': 'Socials',
    };
    buttonToTab.forEach((keyName, label) {
      testWidgets('NV-4 Home button $keyName opens the $label tab',
          (tester) async {
        await _pumpShell(tester);
        final button = find.byKey(Key(keyName));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(_selectedIndex(tester), tabLabels.indexOf(label));
        _expectOnlyPage(label);
      });
    });
  });

  group('MainShell accessibility and layout', () {
    testWidgets('NV-5 each tab is at least 44 x 44 to tap', (tester) async {
      await _pumpShell(tester);

      for (var i = 0; i < tabLabels.length; i++) {
        final size = tester.getSize(_destinations().at(i));
        expect(size.width, greaterThanOrEqualTo(44), reason: tabLabels[i]);
        expect(size.height, greaterThanOrEqualTo(44), reason: tabLabels[i]);
      }
    });

    testWidgets('NV-6 tabs are announced as buttons, and the selected one as selected',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpShell(tester);

      for (var selected = 0; selected < tabLabels.length; selected++) {
        await _openTab(tester, tabLabels[selected]);
        for (var i = 0; i < tabLabels.length; i++) {
          final node = tester.getSemantics(_destinations().at(i));
          final reason =
              '${tabLabels[i]} while ${tabLabels[selected]} is selected';
          expect(node, isSemantics(isButton: true, isSelected: i == selected),
              reason: reason);
          // Flutter adds a position hint ("Tab 1 of 3") after the label.
          expect(node.label, startsWith(tabLabels[i]), reason: reason);
        }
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
      testWidgets('NV-7 fits without layout errors on $name', (tester) async {
        await _pumpShell(tester, size: size);

        for (final label in tabLabels) {
          await _openTab(tester, label);
          expect(tester.takeException(), isNull, reason: label);
          expect(_navBar(), findsOneWidget, reason: label);
        }
      });
    });

    testWidgets('NV-7b the bar sits at the bottom edge of the screen',
        (tester) async {
      const size = Size(390, 844);
      await _pumpShell(tester, size: size);

      expect(tester.getBottomLeft(_navBar()).dy, closeTo(size.height, 1));
    });
  });

  group('MainShell behavior', () {
    testWidgets('NV-8 Home keeps its scroll position', (tester) async {
      await _pumpShell(tester, size: const Size(375, 667));

      final scrollable = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(Scrollable),
      );
      await tester.drag(scrollable, const Offset(0, -300));
      await tester.pumpAndSettle();
      final before = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(before, greaterThan(0));

      await _openTab(tester, 'Discography');
      await _openTab(tester, 'Home');

      final after = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(after, before);
    });

    for (final label in ['Discography', 'Socials']) {
      testWidgets('NV-9 $label has no Back arrow', (tester) async {
        await _pumpShell(tester);
        await _openTab(tester, label);

        expect(find.byTooltip('Back'), findsNothing);
      });
    }

    testWidgets('NV-10 a tab change shows the new page within 1 second',
        (tester) async {
      await _pumpShell(tester);

      await tester.tap(_tab('Discography'));
      await tester.pump(const Duration(milliseconds: 999));

      expect(pages['Discography'], findsOneWidget);
    });
  });

  group('MainShell remembers the page', () {
    const starts = {'Discography': 1, 'Socials': 2};
    starts.forEach((label, index) {
      testWidgets('NV-11 can start on the $label tab', (tester) async {
        await _pumpShell(tester, initialIndex: index);

        expect(_selectedIndex(tester), index);
        _expectOnlyPage(label);
      });
    });

    testWidgets('NV-12 reports each tab change with the new tab number',
        (tester) async {
      final seen = <int>[];
      await _pumpShell(tester, onTabChanged: seen.add);

      await _openTab(tester, 'Discography');
      await _openTab(tester, 'Socials');
      await _openTab(tester, 'Home');

      expect(seen, [1, 2, 0]);
    });

    testWidgets('NV-12 tapping the selected tab reports nothing',
        (tester) async {
      final seen = <int>[];
      await _pumpShell(tester, onTabChanged: seen.add);

      await _openTab(tester, 'Home');

      expect(seen, isEmpty);
    });

    const buttonToIndex = {
      'home-see-playlists': 1,
      'home-follow-along': 2,
    };
    buttonToIndex.forEach((keyName, index) {
      testWidgets('NV-13 Home button $keyName reports tab $index',
          (tester) async {
        final seen = <int>[];
        await _pumpShell(tester, onTabChanged: seen.add);
        final button = find.byKey(Key(keyName));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(seen, [index]);
      });
    });
  });
}
