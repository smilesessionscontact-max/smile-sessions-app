import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// The playlist file could not be loaded (download failed, or nothing usable
/// was saved).
class PlaylistLoadException implements Exception {
  PlaylistLoadException(this.message);

  final String message;

  @override
  String toString() => 'PlaylistLoadException: $message';
}

/// Where the playlist file's text comes from. Keeping this small and separate
/// means the web address (or the whole approach) can change without touching
/// the screens.
abstract interface class PlaylistSource {
  /// Returns the file's text, or throws [PlaylistLoadException].
  Future<String> fetch();
}

/// Downloads the file over HTTPS. Spec: docs/specs/phase-2-playlists.md (HS-1 to HS-5).
class HttpPlaylistSource implements PlaylistSource {
  HttpPlaylistSource({
    required this.url,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final Uri url;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<String> fetch() async {
    try {
      final response = await _client.get(url).timeout(timeout);
      if (response.statusCode != 200) {
        throw PlaylistLoadException(
          'The server answered with status ${response.statusCode}.',
        );
      }
      // Decode as UTF-8 ourselves so emoji and accents survive.
      return utf8.decode(response.bodyBytes);
    } on PlaylistLoadException {
      rethrow;
    } on TimeoutException {
      throw PlaylistLoadException('The download took longer than $timeout.');
    } on Exception catch (e) {
      throw PlaylistLoadException('The download failed: $e');
    }
  }
}
