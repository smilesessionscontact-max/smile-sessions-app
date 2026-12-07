import 'package:flutter/foundation.dart';

/// Remembers that something unexpected went wrong, so the app can show the
/// Error screen. Spec: docs/specs/phase-4-behavior-polish.md (ER-3, ER-4).
class ErrorReporter extends ChangeNotifier {
  Object? _error;

  bool get hasError => _error != null;

  /// Records [error]. Harmless layout overflow warnings are ignored: they are
  /// a developer notice, not something the listener should see.
  void report(Object error, [StackTrace? stack]) {
    if (error.toString().contains('A RenderFlex overflowed')) return;
    _error = error;
    notifyListeners();
  }

  /// Used by FlutterError.onError.
  void reportFlutterError(FlutterErrorDetails details) {
    report(details.exception, details.stack);
  }

  /// Forgets the error (the listener tapped Try again).
  void clear() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
