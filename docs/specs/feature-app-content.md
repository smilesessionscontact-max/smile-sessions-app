# Feature spec: app-only content (curator note, tracklist, playlist detail screen)

Status: draft for build.
Tests: `test/models/playlist_content_test.dart`, `test/screens/playlist_detail_screen_test.dart`,
`test/screens/discography_app_content_test.dart` (fixture in `test/helpers/app_content_fixtures.dart`).

## Why

- New user story, to be added to the Technical Spec (Section 3):
  **US-5** As an Apple app reviewer, I want to see content that exists only in the app so that
  I can confirm the app is not just a repackaged website.
- App Review guideline 4.2 (and 4.2.2) is the biggest rejection risk in the Technical Spec,
  Section 10. A screen of original content that the website does not show is the clearest answer.
- It is also a real benefit to listeners: they learn why a playlist was made and what is in it.

## Decisions (from the owner)

- Each playlist can have a **curator note** and a **tracklist**, stored in `playlists.json` so they can
  be added or edited without an App Store release. They are shown only in the app.
- Tapping a card's "See notes and tracklist" opens a **playlist detail screen**: the playlist's
  details, the note, the tracklist, the Listen buttons and Share.
- The owner writes the real notes and tracklists. The build and tests use sample content only.
  Nothing in the app invents tracks.

## Data (playlists.json)

Two new optional fields on a playlist:

```json
"curatorNote": "Why these songs lift me up.",
"tracks": [
  { "title": "Song name", "artist": "Artist name" },
  { "title": "Another song" }
]
```

### Reading the data (AC-1)

| ID | Requirement |
|----|-------------|
| AC-1a | `curatorNote` (text) and `tracks` (list of title and artist) are read from each playlist, in order. |
| AC-1b | A playlist without them has an empty note and no tracks. Existing playlists keep working unchanged. |
| AC-1c | A track needs a title; one without a title (or a blank one) is skipped. `artist` is optional. Spaces around text are trimmed. Entries that are not objects are skipped. |
| AC-1d | Wrong types (for example a number as the note, or a text or object as `tracks`) are ignored; the playlist still appears. One mistake never hides a playlist. |
| AC-1e | A playlist "has app content" when it has a note or at least one track. |

## Playlist detail screen (AC-2)

| ID | Requirement |
|----|-------------|
| AC-2a | The app bar shows the playlist title, with a Back button. The body shows the mood (emoji and label), the tagline and the description. |
| AC-2b | If there is a note, it is shown under the heading "From the curator". |
| AC-2c | If there are tracks, they are shown under the heading "Tracklist", numbered from 1: "1. Title - Artist", or "3. Title" when there is no artist. |
| AC-2d | A section with nothing to show is left out completely, with no empty heading. With neither, only the basic details show. |
| AC-2e | The Listen buttons and the Share button work here exactly as on the card: Listen opens that link, Share opens the share sheet with the same message. Keys: `detail-listen-<n>`, `detail-share`. |
| AC-2f | If the share sheet cannot open, the listener sees "We couldn't open sharing." |
| AC-2g | Both headings are announced as headings by a screen reader. |
| AC-2h | Each track is announced as "Track 1: Title by Artist" (or "Track 3: Title" with no artist). Keys: `track-<n>`, counting from 0. |
| AC-2i | The screen scrolls and nothing overflows at 200% text size on a small landscape phone. |

## Opening it from the Discography page (AC-3)

| ID | Requirement |
|----|-------------|
| AC-3a | A card whose playlist has app content shows a "See notes and tracklist" button (key `details-<card number>`). A card without app content shows none, so no empty screen can be opened. |
| AC-3b | The button is at least 44 high and wide, and is announced as a button named "See notes and tracklist for <title>". |
| AC-3c | Tapping it opens the detail screen for that card's playlist (not another). |
| AC-3d | Going Back returns to the Discography page with the mood filter still applied. |
| AC-3e | In the real app flow, Back from the detail screen returns to the Discography tab. |

## Design notes

- `Playlist` gets `curatorNote` (default empty), `tracks` (default none) and `hasAppContent`.
  New class `PlaylistTrack(title, artist)`. `parsePlaylists` stays lenient.
- The Listen and Share buttons move into one shared widget, `PlaylistActions`, used by both the
  card and the detail screen. Existing keys on the card do not change.
- `lib/screens/playlist_detail_screen.dart`: `PlaylistDetailScreen(playlist, linkOpener, sharer)`,
  opened with a normal push so the Back button works. It scrolls.
- Website: `tools/build_playlists.py` leaves `curatorNote` and `tracks` out of the website's own
  data file (so the site stays as it is: app-only) and checks them for mistakes.

## Manual checks

| ID | Check |
|----|-------|
| MT-24 | Real iPhone or simulator: on Discography tap "See notes and tracklist". The detail screen looks right (note, numbered tracks, Listen, Share). Back returns to the same place. |
| MT-25 | Edit `playlists.json` with a note and tracks for a real playlist, run `python3 tools/build_playlists.py`, redeploy the website, then pull to refresh in the app: the new content appears with no app update. The website's Discography page still shows no note or tracklist. |
| MT-26 | VoiceOver: both headings are read as headings and each track is read as "Track n: ...". |
| MT-27 | Before submitting to Apple, the live playlists in `playlists.json` have a real curator note and tracklist (at least the first playlist), so a reviewer finds the content within two taps. |

## Out of scope

- Writing the real notes and tracklists (the owner does this).
- Artwork, audio previews, or editing content inside the app.
