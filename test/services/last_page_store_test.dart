// Spec: docs/specs/phase-4-behavior-polish.md (LP-1 to LP-3)
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smile_sessions_app/services/last_page_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('LP-1 reads nothing when nothing was saved', () async {
    expect(await SharedPreferencesLastPageStore().read(), isNull);
  });

  test('LP-2 reads back the saved page, and saving again replaces it',
      () async {
    final store = SharedPreferencesLastPageStore();

    await store.write(2);
    expect(await store.read(), 2);

    await store.write(1);
    expect(await SharedPreferencesLastPageStore().read(), 1);
  });

  test('LP-3 a value that is not one of the three pages counts as nothing',
      () async {
    for (final bad in [-1, 3, 99]) {
      SharedPreferences.setMockInitialValues({'last_page_v1': bad});

      expect(await SharedPreferencesLastPageStore().read(), isNull,
          reason: '$bad');
    }
  });
}
