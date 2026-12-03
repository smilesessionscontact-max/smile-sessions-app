import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Stand-in page so Home has somewhere to go. The real Socials page
/// (Instagram, Spotify, SoundCloud, YouTube links) comes in a later phase.
class SocialsScreen extends StatelessWidget {
  const SocialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Socials')),
      body: const Center(child: Text('Social links are coming soon.')),
    );
  }
}
