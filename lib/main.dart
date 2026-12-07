import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:smile_sessions_app/app.dart';
import 'package:smile_sessions_app/services/error_reporter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final reporter = ErrorReporter();

  // Unexpected errors show the Error screen (spec ER-3).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reporter.reportFlutterError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.report(error, stack);
    return true;
  };

  runApp(SmileSessionsApp(errorReporter: reporter));
}
