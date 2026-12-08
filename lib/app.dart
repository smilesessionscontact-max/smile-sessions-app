import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'screens/error_screen.dart';
import 'screens/loading_screen.dart';
import 'screens/main_shell.dart';
import 'services/error_reporter.dart';
import 'services/last_page_store.dart';
import 'services/link_opener.dart';
import 'services/playlist_cache.dart';
import 'services/playlist_repository.dart';
import 'services/playlist_sharer.dart';
import 'services/playlist_source.dart';
import 'theme/app_theme.dart';

/// The Smile Sessions app: opens on the loading screen, then moves to the
/// main shell, on the page the listener was last on (Home the first time).
///
/// Tests pass their own [repository], [linkOpener], [lastPageStore] and
/// [errorReporter] so nothing touches the network, the phone's storage or a
/// real link. The real app builds the real ones.
///
/// Spec: docs/specs/phase-4-behavior-polish.md (AP-5 to AP-10, ER-3).
class SmileSessionsApp extends StatefulWidget {
  const SmileSessionsApp({
    super.key,
    this.loadingDuration = LoadingScreen.defaultDisplayDuration,
    this.repository,
    this.linkOpener,
    this.lastPageStore,
    this.errorReporter,
    this.sharer,
  });

  final Duration loadingDuration;
  final PlaylistRepository? repository;
  final LinkOpener? linkOpener;
  final LastPageStore? lastPageStore;
  final ErrorReporter? errorReporter;
  final PlaylistSharer? sharer;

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

  late final LastPageStore _lastPageStore =
      widget.lastPageStore ?? SharedPreferencesLastPageStore();

  late final ErrorReporter _errorReporter =
      widget.errorReporter ?? ErrorReporter();

  /// The saved page, read while the loading screen is showing.
  late final Future<int> _savedPage;

  Future<int> _readSavedPage() async {
    try {
      return await _lastPageStore.read() ?? 0;
    } on Object {
      return 0; // could not read it: start on Home
    }
  }

  Future<void> _savePage(int index) async {
    try {
      await _lastPageStore.write(index);
    } on Object {
      // Not being able to remember the page must never bother the listener.
    }
  }

  @override
  void initState() {
    super.initState();
    _savedPage = _readSavedPage(); // start reading right away
  }

  Future<void> _openShell(NavigatorState navigator) async {
    final index = await _savedPage;
    if (!mounted) return;
    // Replace (not push) so the user cannot go back to the loading screen.
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShell(
          repository: _repository,
          linkOpener: _linkOpener,
          initialIndex: index,
          onTabChanged: _savePage,
          sharer: widget.sharer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Sessions',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // When something unexpected goes wrong, the Error screen is shown on top.
      // The pages stay alive underneath (just hidden), so Try again brings the
      // listener back to the same page.
      builder: (context, child) => ListenableBuilder(
        listenable: _errorReporter,
        builder: (context, _) => Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: _errorReporter.hasError,
              child: child ?? const SizedBox.shrink(),
            ),
            if (_errorReporter.hasError)
              ErrorScreen(onRetry: _errorReporter.clear),
          ],
        ),
      ),
      home: Builder(
        builder: (context) => LoadingScreen(
          displayDuration: widget.loadingDuration,
          onDone: () => _openShell(Navigator.of(context)),
        ),
      ),
    );
  }
}
