import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

/// Opens the iOS share sheet. Kept as a tiny interface so the logic in
/// PlaylistSharer can be tested without a phone.
abstract interface class ShareLauncher {
  /// Opens the share sheet with [text]. [origin] is the on-screen rectangle of
  /// the button that was tapped; on iPad the sheet appears next to it.
  Future<void> share(String text, {String? subject, Rect? origin});
}

/// The real launcher, using the share_plus package.
class PackageShareLauncher implements ShareLauncher {
  @override
  Future<void> share(String text, {String? subject, Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
    );
  }
}
