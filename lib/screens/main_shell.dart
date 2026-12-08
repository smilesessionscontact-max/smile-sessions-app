import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../services/link_opener.dart';
import '../services/playlist_repository.dart';
import '../services/playlist_sharer.dart';
import '../theme/app_colors.dart';
import 'discography_screen.dart';
import 'home_screen.dart';
import 'socials_screen.dart';

/// Holds the three main pages and the bottom navigation bar.
///
/// Spec: docs/specs/phase-1-navigation.md (NV-1 to NV-10). The bar sits at the
/// bottom so it can be reached with a thumb. The pages are kept alive side by
/// side (IndexedStack), so switching is instant and Home keeps its scroll
/// position.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.repository,
    required this.linkOpener,
    this.initialIndex = 0,
    this.onTabChanged,
    this.sharer,
  });

  final PlaylistRepository repository;
  final LinkOpener linkOpener;

  /// Which tab to start on (0 Home, 1 Discography, 2 Socials).
  /// Spec: docs/specs/phase-4-behavior-polish.md (NV-11).
  final int initialIndex;

  /// Called with the new tab number whenever the tab changes (NV-12, NV-13).
  final ValueChanged<int>? onTabChanged;

  /// Opens the share sheet from the Discography page (default: the real one).
  final PlaylistSharer? sharer;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _home = 0;
  static const int _discography = 1;
  static const int _socials = 2;

  late int _index = widget.initialIndex;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenDiscography: () => _select(_discography),
            onOpenSocials: () => _select(_socials),
          ),
          DiscographyScreen(
            repository: widget.repository,
            linkOpener: widget.linkOpener,
            sharer: widget.sharer,
          ),
          SocialsScreen(linkOpener: widget.linkOpener),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('main-nav'),
        selectedIndex: _index,
        onDestinationSelected: _select,
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.mistDim,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Discography',
          ),
          NavigationDestination(
            icon: Icon(Icons.share_outlined),
            selectedIcon: Icon(Icons.share),
            label: 'Socials',
          ),
        ],
      ),
    );
  }
}
