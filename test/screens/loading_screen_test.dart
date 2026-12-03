// Spec reference: Technical Spec, Section 6, Primary flow: "Upon opening the
// app, the user will see a loading page to indicate that the app is starting
// up, and within less than 2 seconds, the user is taken to the Home page."
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/loading_screen.dart';

Widget _host(Widget child) => MaterialApp(home: child);

void main() {
  group('LoadingScreen', () {
    testWidgets('LD-1 shows the app name, the logo and a progress indicator',
        (tester) async {
      await tester.pumpWidget(_host(LoadingScreen(onDone: () {})));

      expect(find.text('Smile Sessions'), findsOneWidget);
      expect(find.byKey(const Key('loading-logo')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('LD-2 tells screen readers that the app is loading',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(LoadingScreen(onDone: () {})));

      expect(
        find.bySemanticsLabel(RegExp('Smile Sessions is loading')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('LD-3 calls onDone once, and only after its display time',
        (tester) async {
      var doneCount = 0;
      await tester.pumpWidget(_host(LoadingScreen(
        displayDuration: const Duration(milliseconds: 1500),
        onDone: () => doneCount++,
      )));

      await tester.pump(const Duration(milliseconds: 1400));
      expect(doneCount, 0);

      await tester.pump(const Duration(milliseconds: 200));
      expect(doneCount, 1);

      await tester.pump(const Duration(seconds: 5));
      expect(doneCount, 1);
    });

    test('LD-4 the default display time is under 2 seconds', () {
      expect(
        LoadingScreen.defaultDisplayDuration.inMilliseconds,
        lessThan(2000),
      );
    });

    testWidgets('LD-5 does not call onDone if it is removed early',
        (tester) async {
      var doneCount = 0;
      await tester.pumpWidget(_host(LoadingScreen(onDone: () => doneCount++)));

      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump(const Duration(seconds: 5));

      expect(doneCount, 0);
    });
  });
}
