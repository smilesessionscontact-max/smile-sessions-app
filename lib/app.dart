import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'screens/loading_screen.dart';
import 'screens/main_shell.dart';
import 'services/link_opener.dart';
import 'services/playlist_cache.dart';
import 'services/playlist_repository.dart';
import 'services/playlist_source.dart';
import 'theme/app_theme.dart';

/// The Smile Sessions app: opens on the loading screen, then moves to the
/// main shell (Home with the bottom navigation bar).
///
/// Tests pass their own [repository] and [linkOpener] so nothing touches the
/// network or opens a real link. The real
/// app builds one that downloads the playlists from the website.
class SmileSessionsApp extends StatefulWidget {
  const SmileSessionsApp({
    super.key,
    this.loadingDuration = LoadingScreen.defaultDisplayDuration,
    this.repository,
    this.linkOpener,
  });

  final Duration loadingDuration;
  final PlaylistRepository? repository;
  final LinkOpener? linkOpener;

  @override
  State<SmileSessionsApp> createState() => _SmileSessionsAppState();
}

class _SmileSessionsAppState extends State<SmileSessionsApp> {
  late final PlaylistRepository _repository = widget.repository ??
      PlaylistRepository(
        source: HttpPlaylistSource(url: Uri.parse(AppConfig.playlistsUrl)),
        cache: SharedPreferencesPlaylistCache(),
      );

  late final LinkOpener _linkOpener =
      widget.linkOpener ?? LinkOpener(launcher: PackageUrlLauncher());

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Sessions',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => LoadingScreen(
          displayDuration: widget.loadingDuration,
          // Replace (not push) so the user cannot go back to the loading screen.
          onDone: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => MainShell(
                repository: _repository,
                linkOpener: _linkOpener,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
