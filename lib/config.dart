/// Settings that change per environment, kept in one place.
class AppConfig {
  const AppConfig._();

  /// Where the app downloads the playlist file from: the `playlists.json` file
  /// on the Smile Sessions Netlify website.
  static const String playlistsUrl = 'https://smilesesh.com/playlists.json';
}
