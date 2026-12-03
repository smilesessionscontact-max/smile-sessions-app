import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../services/link_opener.dart';

const String couldNotOpenLinkText = "We couldn't open that link.";

/// Opens [url] and, if nothing could open it, tells the user.
Future<void> openLinkOrExplain(
  BuildContext context,
  LinkOpener opener,
  String url,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final opened = await opener.open(url);
  if (!opened) {
    messenger.showSnackBar(const SnackBar(content: Text(couldNotOpenLinkText)));
  }
}
