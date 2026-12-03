import 'playlist.dart';

/// A mood (a group of playlists), shown as a filter chip.
class Mood {
  const Mood({required this.key, required this.label, required this.emoji});

  final String key;
  final String label;
  final String emoji;
}

/// The moods in [playlists], each once, in the order its first playlist appears.
/// A mood's label and emoji come from that first playlist.
/// Spec: docs/specs/phase-3-discography-socials.md (MF-1 to MF-3).
List<Mood> moodsOf(List<Playlist> playlists) {
  final seen = <String>{};
  final moods = <Mood>[];
  for (final playlist in playlists) {
    if (seen.add(playlist.moodKey)) {
      moods.add(
        Mood(
          key: playlist.moodKey,
          label: playlist.moodLabel,
          emoji: playlist.moodEmoji,
        ),
      );
    }
  }
  return moods;
}

/// The playlists with [moodKey], in order. A null [moodKey] means all of them.
/// Spec: docs/specs/phase-3-discography-socials.md (MF-4 to MF-6).
List<Playlist> filterByMood(List<Playlist> playlists, String? moodKey) {
  if (moodKey == null) return List.of(playlists);
  return playlists.where((p) => p.moodKey == moodKey).toList();
}
