// Spec: docs/specs/phase-4-behavior-polish.md (TS-1 to TS-6)
// Technical Spec, Section 7: accessibility includes text size.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/error_screen.dart';
import 'package:smile_sessions_app/screens/loading_screen.dart';
import 'package:smile_sessions_app/screens/main_shell.dart';

import '../helpers/fakes.dart';

void _setUp(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _visit(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(
      of: find.byKey(const Key('main-nav')),
      matching: find.text(tab),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the visible list or page to the end so every part gets laid out.
Future<void> _scrollThrough(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).hitTestable();
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 4; i++) {
    await tester.drag(scrollable.first, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }
}

void main() {
  const sizes = <String, Size>{
    'a small portrait phone': Size(375, 667),
    'a small landscape phone': Size(667, 375),
  };
  const scales = [1.5, 2.0];

  var n = 0;
  for (final scale in scales) {
    sizes.forEach((name, size) {
      n++;
      testWidgets(
        'TS-$n all tabs fit at ${(scale * 100).round()}% text on $name',
        (tester) async {
          _setUp(tester, size, scale);
          await tester.pumpWidget(
            MaterialApp(
              home: MainShell(
                repository: fakeRepository(
                  source: FakePlaylistSource(body: sampleJson),
                ),
                linkOpener: fakeLinkOpener(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          for (final tab in ['Home', 'Discography', 'Socials']) {
            await _visit(tester, tab);
            await _scrollThrough(tester);
            expect(tester.takeException(), isNull, reason: tab);
          }
        },
      );
    });
  }

  testWidgets('TS-5 the Error screen fits at 200% text on a small landscape phone',
      (tester) async {
    _setUp(tester, const Size(667, 375), 2.0);
    await tester.pumpWidget(MaterialApp(home: ErrorScreen(onRetry: () {})));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('TS-6 the loading screen fits at 200% text on a small landscape phone',
      (tester) async {
    _setUp(tester, const Size(667, 375), 2.0);
    await tester.pumpWidget(MaterialApp(home: LoadingScreen(onDone: () {})));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Smile Sessions'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2)); // let its timer finish
  });
}
