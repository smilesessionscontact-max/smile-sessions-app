// Spec: docs/specs/phase-2-playlists.md (HS-1 to HS-5)
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smile_sessions_app/services/playlist_source.dart';

final url = Uri.parse('https://example.test/playlists.json');

HttpPlaylistSource sourceFor(
  Future<http.Response> Function(http.Request) handler, {
  Duration timeout = const Duration(seconds: 10),
}) {
  return HttpPlaylistSource(
    url: url,
    client: MockClient(handler),
    timeout: timeout,
  );
}

void main() {
  test('HS-1 returns the response text with emoji and accents intact',
      () async {
    const body = '{"playlists":[{"title":"Café ☀️ 🌿"}]}';
    final source = sourceFor(
      (_) async => http.Response.bytes(utf8.encode(body), 200),
    );

    expect(await source.fetch(), body);
  });

  test('HS-2 does a GET on the configured address', () async {
    http.Request? seen;
    final source = sourceFor((request) async {
      seen = request;
      return http.Response('{}', 200);
    });

    await source.fetch();

    expect(seen!.method, 'GET');
    expect(seen!.url, url);
  });

  for (final status in [404, 500]) {
    test('HS-3 status $status is a failed load', () async {
      final source = sourceFor((_) async => http.Response('nope', status));

      await expectLater(
        source.fetch(),
        throwsA(isA<PlaylistLoadException>()),
      );
    });
  }

  test('HS-4 a network error is a failed load', () async {
    final source = sourceFor(
      (_) async => throw http.ClientException('offline'),
    );

    await expectLater(source.fetch(), throwsA(isA<PlaylistLoadException>()));
  });

  test('HS-5 no answer within the time limit is a failed load', () async {
    final source = sourceFor(
      (_) => Completer<http.Response>().future, // never answers
      timeout: const Duration(milliseconds: 50),
    );

    await expectLater(source.fetch(), throwsA(isA<PlaylistLoadException>()));
  });
}
