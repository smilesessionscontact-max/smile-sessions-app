// App-level flow tests (the starter counter test was replaced).
// Spec reference: Technical Spec, Section 6, Primary flow: the user sees a
// loading page when the app opens, then within 2 seconds is taken to Home.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/app.dart';
import 'package:smile_sessions_app/screens/home_screen.dart';
import 'package:smile_sessions_app/screens/discography_screen.dart';
import 'package:smile_sessions_app/screens/loading_screen.dart';
import 'package:smile_sessions_app/screens/socials_screen.dart';
import 'package:smile_sessions_app/services/error_reporter.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('AP-1 opens on the loading screen, not on Home', (tester) async {
    await tester.pumpWidget(SmileSessionsApp(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(),
      ));

    expect(find.byType(LoadingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // Let the loading screen finish so the test ends cleanly.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('AP-2 shows Home within 2 seconds of launch', (tester) async {
    await tester.pumpWidget(SmileSessionsApp(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(),
      ));

    // The loading timer fires at 1.5 s and starts the switch to Home; Flutter
    // builds the new page on the next frame, so pump to 2.0 s in two steps.
    await tester.pump(const Duration(milliseconds: 1999));
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('AP-3 the user cannot go back to the loading screen from Home',
      (tester) async {
    await tester.pumpWidget(SmileSessionsApp(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(),
      ));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
    expect(find.byType(LoadingScreen), findsNothing);
  });

  testWidgets('AP-4 after loading, the app shows Home with the bottom bar',
      (tester) async {
    await tester.pumpWidget(SmileSessionsApp(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
        lastPageStore: InMemoryLastPageStore(),
      ));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('main-nav')), findsOneWidget);
  });

  group('AP last page', () {
    Future<void> launch(
      WidgetTester tester,
      InMemoryLastPageStore store, {
      ErrorReporter? reporter,
    }) async {
      await tester.pumpWidget(
        SmileSessionsApp(
          repository: fakeRepository(),
          linkOpener: fakeLinkOpener(),
          lastPageStore: store,
          errorReporter: reporter,
        ),
      );
    }

    Future<void> finishLoading(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    int selectedTab(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byKey(const Key('main-nav'))).selectedIndex;

    testWidgets('AP-5 the first launch opens Home', (tester) async {
      await launch(tester, InMemoryLastPageStore());
      await finishLoading(tester);

      expect(selectedTab(tester), 0);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('AP-6 reopens on the saved Discography tab after the loading screen',
        (tester) async {
      await launch(tester, InMemoryLastPageStore(stored: 1));

      expect(find.byType(LoadingScreen), findsOneWidget);

      await finishLoading(tester);

      expect(find.byType(LoadingScreen), findsNothing);
      expect(selectedTab(tester), 1);
      expect(find.byType(DiscographyScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('AP-7 reopens on the saved Socials tab', (tester) async {
      await launch(tester, InMemoryLastPageStore(stored: 2));
      await finishLoading(tester);

      expect(selectedTab(tester), 2);
      expect(find.byType(SocialsScreen), findsOneWidget);
    });

    testWidgets('AP-8 changing tab saves the new tab', (tester) async {
      final store = InMemoryLastPageStore();
      await launch(tester, store);
      await finishLoading(tester);

      await tester.tap(find.descendant(
        of: find.byKey(const Key('main-nav')),
        matching: find.text('Socials'),
      ));
      await tester.pumpAndSettle();
      expect(store.stored, 2);

      await tester.tap(find.descendant(
        of: find.byKey(const Key('main-nav')),
        matching: find.text('Discography'),
      ));
      await tester.pumpAndSettle();
      expect(store.stored, 1);
    });

    testWidgets('AP-9 opens Home if the saved page cannot be read',
        (tester) async {
      await launch(tester, InMemoryLastPageStore(stored: 2, failReads: true));
      await finishLoading(tester);

      expect(selectedTab(tester), 0);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('AP-10 tab changes still work if saving fails', (tester) async {
      await launch(tester, InMemoryLastPageStore(failWrites: true));
      await finishLoading(tester);

      await tester.tap(find.descendant(
        of: find.byKey(const Key('main-nav')),
        matching: find.text('Socials'),
      ));
      await tester.pumpAndSettle();

      expect(selectedTab(tester), 2);
      expect(find.byType(SocialsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ER-3a an unexpected error shows the Error screen',
        (tester) async {
      final reporter = ErrorReporter();
      await launch(tester, InMemoryLastPageStore(), reporter: reporter);
      await finishLoading(tester);
      expect(find.byKey(const Key('error-screen')), findsNothing);

      reporter.report(Exception('boom'));
      await tester.pump();

      expect(find.byKey(const Key('error-screen')), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('ER-3b Try again returns to the same page', (tester) async {
      final reporter = ErrorReporter();
      await launch(tester, InMemoryLastPageStore(), reporter: reporter);
      await finishLoading(tester);
      await tester.tap(find.descendant(
        of: find.byKey(const Key('main-nav')),
        matching: find.text('Socials'),
      ));
      await tester.pumpAndSettle();

      reporter.report(Exception('boom'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('error-retry')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error-screen')), findsNothing);
      expect(reporter.hasError, isFalse);
      expect(selectedTab(tester), 2);
      expect(find.byType(SocialsScreen), findsOneWidget);
    });
  });
}
