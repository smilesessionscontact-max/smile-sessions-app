// Spec: docs/specs/phase-4-behavior-polish.md (ER-1a, ER-1b, ER-2)
// Technical Spec, Section 6: the Error screen notifies the user of an error
// or downtime.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/screens/error_screen.dart';

const retryKey = Key('error-retry');

Future<void> _pump(WidgetTester tester, {VoidCallback? onRetry}) async {
  await tester.pumpWidget(
    MaterialApp(home: ErrorScreen(onRetry: onRetry ?? () {})),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ER-1a says something went wrong and offers Try again',
      (tester) async {
    await _pump(tester);

    expect(find.byKey(const Key('error-screen')), findsOneWidget);
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.byKey(retryKey), findsOneWidget);
  });

  testWidgets('ER-1b Try again is at least 44 x 44 and announced as a button',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    final size = tester.getSize(find.byKey(retryKey));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
    expect(
      tester.getSemantics(find.byKey(retryKey)),
      isSemantics(isButton: true, label: 'Try again'),
    );
    handle.dispose();
  });

  testWidgets('ER-2 tapping Try again runs the retry', (tester) async {
    var retries = 0;
    await _pump(tester, onRetry: () => retries++);

    await tester.tap(find.byKey(retryKey));
    await tester.pump();

    expect(retries, 1);
  });
}
