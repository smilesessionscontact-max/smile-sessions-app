import 'package:url_launcher/url_launcher.dart' as url_launcher;

/// The two ways the phone can open a link. Kept as a tiny interface so the
/// logic in [LinkOpener] can be tested without a phone.
abstract interface class UrlLauncher {
  /// Opens the link only if an installed app handles it (for example Spotify).
  /// Returns false if no app does.
  Future<bool> launchInApp(Uri url);

  /// Opens the link in the browser (Safari).
  Future<bool> launchInBrowser(Uri url);
}

/// The real launcher, using the url_launcher package.
class PackageUrlLauncher implements UrlLauncher {
  @override
  Future<bool> launchInApp(Uri url) => url_launcher.launchUrl(
        url,
        mode: url_launcher.LaunchMode.externalNonBrowserApplication,
      );

  @override
  Future<bool> launchInBrowser(Uri url) => url_launcher.launchUrl(
        url,
        mode: url_launcher.LaunchMode.externalApplication,
      );
}

/// Opens a web link: the streaming app if it is installed, otherwise Safari.
/// Only http and https links are opened.
/// Spec: docs/specs/phase-3-discography-socials.md (LO-1 to LO-6).
class LinkOpener {
  LinkOpener({required this.launcher});

  final UrlLauncher launcher;

  /// Returns true if something opened the link, false if it was refused or
  /// nothing could open it.
  Future<bool> open(String text) async {
    final uri = Uri.tryParse(text.trim());
    if (uri == null) return false;
    final isWebLink = (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!isWebLink) return false;

    try {
      if (await launcher.launchInApp(uri)) return true;
    } on Exception {
      // No app can open it: fall through to Safari.
    }
    try {
      return await launcher.launchInBrowser(uri);
    } on Exception {
      return false;
    }
  }
}
