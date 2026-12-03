import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../services/playlist_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/playlist_card.dart';

enum _Phase { loading, loaded, failed }

/// The Discography page: a card for each playlist, loaded from the web.
/// Spec: docs/specs/phase-2-playlists.md (DG-1 to DG-12).
class DiscographyScreen extends StatefulWidget {
  const DiscographyScreen({super.key, required this.repository});

  final PlaylistRepository repository;

  static const Key emptyKey = Key('discography-empty');
  static const Key errorKey = Key('discography-error');
  static const Key retryKey = Key('discography-retry');
  static const Key cachedNoteKey = Key('discography-cached-note');

  static const String emptyText = 'No playlists yet. Check back soon.';
  static const String errorText =
      "We couldn't load the playlists. Check your connection and try again.";
  static const String cachedNote =
      "Showing saved playlists. We couldn't check for new ones.";

  @override
  State<DiscographyScreen> createState() => _DiscographyScreenState();
}

class _DiscographyScreenState extends State<DiscographyScreen> {
  _Phase _phase = _Phase.loading;
  PlaylistLoadResult? _result;

  @override
  void initState() {
    super.initState();
    _load(showSpinner: false);
  }

  /// [showSpinner] is false for the first load (already showing the spinner)
  /// and for pull to refresh (which shows its own).
  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner) setState(() => _phase = _Phase.loading);
    try {
      final result = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _result = result;
        _phase = _Phase.loaded;
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _phase = _Phase.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discography')),
      body: switch (_phase) {
        _Phase.loading => const _Loading(),
        _Phase.loaded => _refreshable(_loadedChildren(_result!)),
        _Phase.failed => _refreshable([_error()]),
      },
    );
  }

  /// Every state except loading can be pulled down to refresh. The list is
  /// always scrollable so this works even with one card or none.
  Widget _refreshable(List<Widget> children) {
    return RefreshIndicator(
      onRefresh: () => _load(showSpinner: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: children,
      ),
    );
  }

  List<Widget> _loadedChildren(PlaylistLoadResult result) {
    return [
      if (result.fromCache)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            DiscographyScreen.cachedNote,
            key: DiscographyScreen.cachedNoteKey,
            style: AppText.sectionBody.copyWith(fontSize: 14),
          ),
        ),
      if (result.playlists.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Text(
            DiscographyScreen.emptyText,
            key: DiscographyScreen.emptyKey,
            textAlign: TextAlign.center,
            style: AppText.sectionBody,
          ),
        ),
      for (var i = 0; i < result.playlists.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: KeyedSubtree(
            key: Key('playlist-card-$i'),
            child: PlaylistCard(playlist: result.playlists[i]),
          ),
        ),
    ];
  }

  Widget _error() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        key: DiscographyScreen.errorKey,
        children: [
          const Text(
            DiscographyScreen.errorText,
            textAlign: TextAlign.center,
            style: AppText.sectionBody,
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: DiscographyScreen.retryKey,
            onPressed: _load,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              foregroundColor: AppColors.white,
              minimumSize: const Size(160, 52),
              shape: const StadiumBorder(),
              textStyle: AppText.button,
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Loading playlists',
      child: const ExcludeSemantics(
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.azureDeep,
            strokeWidth: 3,
          ),
        ),
      ),
    );
  }
}
