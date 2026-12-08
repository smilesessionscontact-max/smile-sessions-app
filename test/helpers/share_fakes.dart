// Fakes for the Share button tests: nothing here opens a real share sheet.
import 'dart:ui';

import 'package:smile_sessions_app/services/playlist_sharer.dart';
import 'package:smile_sessions_app/services/share_launcher.dart';

/// One request to open the share sheet.
class ShareCall {
  const ShareCall({required this.text, this.subject, this.origin});

  final String text;
  final String? subject;
  final Rect? origin;
}

/// Records what it was asked to share, and can be told to fail.
class FakeShareLauncher implements ShareLauncher {
  FakeShareLauncher({this.throws = false});

  bool throws;
  final List<ShareCall> calls = [];

  @override
  Future<void> share(String text, {String? subject, Rect? origin}) async {
    calls.add(ShareCall(text: text, subject: subject, origin: origin));
    if (throws) throw Exception('the share sheet could not open');
  }
}

PlaylistSharer fakeSharer({FakeShareLauncher? launcher}) {
  return PlaylistSharer(launcher: launcher ?? FakeShareLauncher());
}
