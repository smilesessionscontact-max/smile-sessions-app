// Spec: docs/specs/phase-4-behavior-polish.md (ER-4a, ER-4b)
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smile_sessions_app/services/error_reporter.dart';

void main() {
  test('ER-4a remembers a reported error, tells listeners, and can be cleared',
      () {
    final reporter = ErrorReporter();
    var notified = 0;
    reporter.addListener(() => notified++);
    expect(reporter.hasError, isFalse);

    reporter.report(Exception('boom'));
    expect(reporter.hasError, isTrue);
    expect(notified, 1);

    reporter.clear();
    expect(reporter.hasError, isFalse);
    expect(notified, 2);

    reporter.clear(); // nothing to clear: no extra notification
    expect(notified, 2);
  });

  test('ER-4b ignores harmless layout overflow warnings', () {
    final reporter = ErrorReporter();
    var notified = 0;
    reporter.addListener(() => notified++);

    reporter.report(
      FlutterError('A RenderFlex overflowed by 12 pixels on the right.'),
    );

    expect(reporter.hasError, isFalse);
    expect(notified, 0);
  });
}
