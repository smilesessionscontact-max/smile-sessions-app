import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../models/mood.dart';
import '../services/link_opener.dart';
import '../services/playlist_sharer.dart';
import '../services/share_launcher.dart';
import '../services/playlist_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/mood_chip.dart';
import '../widgets/open_link.dart';
import '../widgets/playlist_card.dart';
import '../widgets/share_playlist.dart';
import 'playlist_detail_screen.dart';

enum _Phase { loading, loaded, failed }

/// The Discography page: a card for each playlist, loaded from the web.
/// Spec: docs/specs/phase-2-playlists.md (DG-1 to DG-12) and
/// docs/specs/phase-3-discography-socials.md (DG-13 to DG-18, LB-1 to LB-5).
class DiscographyScreen extends StatefulWidget {
  const DiscographyScreen({
    super.key,
    required this.repository,
    required this.linkOpener,
    this.sharer,
  });

  final PlaylistRepository repository;
  final LinkOpener linkOpener;

  /// Opens the share sheet. Tests pass their own; the real app uses the default.
  final PlaylistSharer? sharer;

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

  /// The chosen mood chip, or null for All Playlists.
  String? _moodKey;

  late final PlaylistSharer _sharer =
      widget.sharer ?? PlaylistSharer(launcher: PackageShareLauncher());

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
        // If a refresh removed the chosen mood, go back to All Playlists.
        if (_moodKey != null &&
            !result.playlists.any((p) => p.moodKey == _moodKey)) {
          _moodKey = null;
        }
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
      if (result.playlists.isNotEmpty) ...[
        _chips(result),
        const SizedBox(height: 16),
        for (final entry in filterByMood(result.playlists, _moodKey).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: KeyedSubtree(
              key: Key('playlist-card-${entry.$1}'),
              child: PlaylistCard(
                playlist: entry.$2,
                index: entry.$1,
                onOpenLink: (url) =>
                    openLinkOrExplain(context, widget.linkOpener, url),
                onShare: (origin) =>
                    sharePlaylistOrExplain(context, _sharer, entry.$2, origin),
                onOpenDetails: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PlaylistDetailScreen(
                      playlist: entry.$2,
                      linkOpener: widget.linkOpener,
                      sharer: _sharer,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ];
  }

  Widget _chips(PlaylistLoadResult result) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        MoodChip(
          key: const Key('mood-chip-all'),
          label: 'All Playlists',
          selected: _moodKey == null,
          onTap: () => setState(() => _moodKey = null),
        ),
        for (final mood in moodsOf(result.playlists))
          MoodChip(
            key: Key('mood-chip-${mood.key}'),
            label: mood.emoji.isEmpty ? mood.label : '${mood.emoji} ${mood.label}',
            selected: _moodKey == mood.key,
            onTap: () => setState(() => _moodKey = mood.key),
          ),
      ],
    );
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
