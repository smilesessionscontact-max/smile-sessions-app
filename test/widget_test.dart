// App-level flow tests (the starter counter test was replaced).
// Spec reference: Technical Spec, Section 6, Primary flow: the user sees a
// loading page when the app opens, then within 2 seconds is taken to Home.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/app.dart';
import 'package:smile_sessions_app/screens/home_screen.dart';
import 'package:smile_sessions_app/screens/loading_screen.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('AP-1 opens on the loading screen, not on Home', (tester) async {
    await tester.pumpWidget(SmileSessionsApp(
        repository: fakeRepository(),
        linkOpener: fakeLinkOpener(),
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
      ));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('main-nav')), findsOneWidget);
  });
}
