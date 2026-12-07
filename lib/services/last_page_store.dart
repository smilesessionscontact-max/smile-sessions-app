import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which main page (tab) the listener was on.
/// Spec: docs/specs/phase-4-behavior-polish.md (LP-1 to LP-3).
abstract class LastPageStore {
  /// The saved tab number (0 Home, 1 Discography, 2 Socials), or null if
  /// nothing valid was saved.
  Future<int?> read();

  Future<void> write(int index);
}

class SharedPreferencesLastPageStore implements LastPageStore {
  static const String key = 'last_page_v1';
  static const int _pageCount = 3;

  @override
  Future<int?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(key);
    if (value == null || value < 0 || value >= _pageCount) return null;
    return value;
  }

  @override
  Future<void> write(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, index);
  }
}
