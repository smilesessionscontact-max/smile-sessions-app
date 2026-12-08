// Sample playlists with app-only content (curator note and tracklist).
// All text here is made up for tests.

/// 0: note and three tracks (the last has no artist). 1: no app content.
/// 2: a note but no tracks.
const appContentJson = '''
{ "playlists": [
  {
    "title": "Daily Driver Vol.1",
    "moodKey": "everyday",
    "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿",
    "tagline": "For background listening",
    "description": "Genre-spanning picks that make positivity the effortless default.",
    "curatorNote": "Made for the drive to work: songs that make the day feel lighter.",
    "tracks": [
      { "title": "Good Day", "artist": "Artist One" },
      { "title": "Sunshine Walk", "artist": "Artist Two" },
      { "title": "Instrumental Glow" }
    ],
    "links": [
      { "platform": "Spotify", "url": "https://open.spotify.com/playlist/example" },
      { "platform": "SoundCloud", "url": "https://on.soundcloud.com/example" },
      { "platform": "YouTube", "url": "https://youtu.be/example" }
    ]
  },
  {
    "title": "Feel-Good Energy",
    "moodKey": "feel-good",
    "moodLabel": "Feel-Good Energy",
    "moodEmoji": "⚡",
    "tagline": "For your main-character energy",
    "description": "Upbeat, modern, and made for your Stories.",
    "links": [ { "platform": "Spotify", "url": "https://open.spotify.com/playlist/two" } ]
  },
  {
    "title": "Chill Positivity",
    "moodKey": "chill",
    "moodLabel": "Chill Positivity",
    "moodEmoji": "🌊",
    "tagline": "For slowing down",
    "description": "Calm, grounding, acoustic-leaning tracks for when you need to exhale.",
    "curatorNote": "For the moment you finally get to sit down.",
    "links": []
  }
] }
''';
