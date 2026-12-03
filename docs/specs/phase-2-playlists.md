# Feature spec: playlists loaded from the web (Phase 2)

Status: draft for build.
Tests: `test/models/playlist_test.dart`, `test/services/*_test.dart`,
`test/screens/discography_screen_test.dart`, plus small updates to
`test/screens/main_shell_test.dart` and `test/widget_test.dart`.

## Decisions (from the owner)

- Playlist updates are loaded from the web, at least for the first version (MVP).
  This settles open question 2 in the Technical Spec and the "bundled vs web" risk
  in Section 10: updates no longer go through App Review.
- The file is hosted on the Smile Sessions Netlify website as `playlists.json`.
  Editing it and re-deploying Netlify updates the app.
- When the download fails, the app shows the last saved copy. It shows an error only
  if it has never loaded the file.
- The Discography page downloads when the app opens, and the user can pull down to
  refresh.

## Why

- Technical Spec, Section 1/4 goal: updating playlists should take about 10 minutes
  and should not need a new App Store release.
- Technical Spec, Section 6: Discography has playlist cards, with Loading, Empty
  and Error states to design. ("No results" belongs to the mood filter, Phase 3.)
- Technical Spec, Section 2 non-goal: no user data stored. The saved copy is
  playlist content, not user data.
- Build Plan, Phase 2: "The Discography page shows a card for each playlist."
  Mood filters and listen buttons are Phase 3.

## The playlist file

`playlists.json`, same fields as the website's `playlists-data.js`:

```json
{ "playlists": [
  {
    "title": "Daily Driver Vol.1",
    "moodKey": "everyday",
    "moodLabel": "Everyday Uplift",
    "moodEmoji": "🌿",
    "tagline": "For background listening",
    "description": "Genre-spanning picks that ...",
    "links": [ { "platform": "Spotify", "url": "https://..." } ]
  }
] }
```

## Behavior

### Reading the file (PL)

| ID | Requirement |
|----|-------------|
| PL-1 | Every field of a playlist and of its links is read, in file order. |
| PL-2 | `moodEmoji`, `tagline`, `description` and `links` are optional. A missing one is empty. |
| PL-3 | A playlist missing `title`, `moodKey` or `moodLabel` is skipped. The others still load. |
| PL-4 | A link missing `platform` or `url` is skipped. The playlist and its other links still load. |
| PL-5 | Text that is not valid JSON is a failed load. |
| PL-6 | JSON without a `playlists` list is a failed load. |
| PL-7 | An empty `playlists` list is valid (the owner can clear every playlist). |

### Downloading (HS)

| ID | Requirement |
|----|-------------|
| HS-1 | A successful response (200) returns the text, with emoji and accents intact (UTF-8). |
| HS-2 | The app does a GET on the configured address. |
| HS-3 | Any other status (for example 404 or 500) is a failed load. |
| HS-4 | A network error is a failed load. |
| HS-5 | No answer within the time limit (10 seconds) is a failed load. |

### Saved copy (CA)

| ID | Requirement |
|----|-------------|
| CA-1 | With nothing saved, reading the saved copy gives nothing. |
| CA-2 | What was saved is read back, and saving again replaces it. |

### Loading logic (RP)

| ID | Requirement |
|----|-------------|
| RP-1 | A good download is returned as fresh and saved as the new saved copy. |
| RP-2 | If the download fails and there is a valid saved copy, that copy is returned, marked as saved. |
| RP-3 | If the download gives bad JSON and there is a valid saved copy, the saved copy is returned and is not overwritten by the bad data. |
| RP-4 | If the download fails and nothing is saved, the load fails. |
| RP-5 | If the download fails and the saved copy is unreadable, the load fails. |
| RP-6 | If saving the copy fails, the load still succeeds. |
| RP-7 | A good download with no playlists is returned as fresh and saved. |

### Discography page (DG)

| ID | Requirement |
|----|-------------|
| DG-1 | While loading, the page shows a progress indicator. |
| DG-2 | After loading, each playlist is a card showing its mood emoji, mood label, tagline, title and description. |
| DG-3 | Cards are in the same order as the file. |
| DG-4 | With no playlists, the page says "No playlists yet. Check back soon." |
| DG-5 | If the load fails and nothing is saved, the page says "We couldn't load the playlists. Check your connection and try again." with a Try again button. |
| DG-6 | Tapping Try again loads again. If it works, the cards appear and the error goes away. |
| DG-7 | When the cards come from the saved copy, a note says "Showing saved playlists. We couldn't check for new ones." The note is not shown for fresh data. |
| DG-8 | Pulling down on the page downloads again and shows the new content. This works with cards and with the empty message. |
| DG-9 | The page downloads once when the app opens. |
| DG-10 | The Try again button is at least 44 x 44. |
| DG-11 | The cards fit without layout errors on small and large phones, portrait and landscape, even with long text. |
| DG-12 | While loading, screen readers hear "Loading playlists". |

## Design

- `Playlist` and `PlaylistLink` (in `lib/models/playlist.dart`) with `parsePlaylists(String json)`.
- `PlaylistSource` (where the text comes from) and `PlaylistCache` (the saved copy)
  are small interfaces, so the web address or storage can change without touching
  the page. `HttpPlaylistSource` uses the `http` package; `SharedPreferencesPlaylistCache`
  uses `shared_preferences`.
- `PlaylistRepository.load()` returns a `PlaylistLoadResult` (playlists plus a
  `fromCache` flag) or throws `PlaylistLoadException`.
- `DiscographyScreen` takes a repository. It shows its states inside a `ListView`
  with `RefreshIndicator`, always scrollable so pull-to-refresh works with few cards.
- `MainShell` and `SmileSessionsApp` pass the repository down. `SmileSessionsApp` builds
  the real one by default; tests pass a fake so nothing touches the network.
- The web address lives in one place, `lib/config.dart`.

## Website changes (not covered by the app's tests)

- Add `playlists.json` at the site root with the current playlist.
- Make the website's Discography page read the same file, so there is one place to edit.
- Netlify serves it with revalidation by default, so edits show up within seconds of a deploy.

## Out of scope for this step

- Mood filter chips and listen buttons (Phase 3). Links are read but not shown yet.
- Reopening to the last page (Phase 4).
