import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Stand-in page so Home has somewhere to go. The real Discography page
/// (playlists, mood filters, listen links) comes in a later phase.
class DiscographyScreen extends StatelessWidget {
  const DiscographyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discography')),
      body: const Center(child: Text('Playlists are coming soon.')),
    );
  }
}
