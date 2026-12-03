# Feature spec: mood filters, listen buttons and Socials links (Phase 3)

Status: draft for build.
Tests: `test/models/mood_test.dart`, `test/services/link_opener_test.dart`,
`test/screens/discography_filters_test.dart`, `test/screens/socials_screen_test.dart`,
plus small updates to the Discography, shell and app tests (they now pass a link opener).

## Decisions (from the owner)

- Build as is: the filter is tested with sample playlists. With one live playlist it
  shows only "All Playlists" and one mood until more playlists are published.
- A listen or social link opens the streaming app if it is installed, otherwise Safari.
- The Socials page is four big link buttons (Instagram, Spotify, SoundCloud, YouTube).

## Why

- Technical Spec, Section 3: US-1 (reach the discography and its Spotify, SoundCloud and
  YouTube links), US-2 (reach the socials page and profile links), FR-4 and FR-5 (reference
  the discography and socials), FR-6 (filter the discography by mood).
- Technical Spec, Section 6: Discography has filter chips, playlist cards and listen buttons
  that deep link; Socials has profile link buttons for Instagram, Spotify, SoundCloud, YouTube.
- Build Plan, Phase 3: "US-1 and US-2 pass on a real iPhone, including the Safari fallback."

## Behavior

### Moods (MF)

| ID | Requirement |
|----|-------------|
| MF-1 | The list of moods has each mood once, in the order its first playlist appears. Two playlists with the same `moodKey` give one mood. |
| MF-2 | With no playlists there are no moods. |
| MF-3 | A mood's label and emoji come from the first playlist that has it. |
| MF-4 | Filtering with no mood chosen returns every playlist, in order. |
| MF-5 | Filtering by a mood returns only the playlists with that `moodKey`, in order. |
| MF-6 | Filtering by a mood nobody has returns nothing. |

### Opening links (LO)

| ID | Requirement |
|----|-------------|
| LO-1 | A link is first tried in the streaming app. If that opens, nothing else is opened. |
| LO-2 | If no app opens it, the link opens in Safari. |
| LO-3 | If trying the app fails with an error, the link opens in Safari. |
| LO-4 | If neither works (or Safari fails with an error), opening reports failure. |
| LO-5 | Only `http` and `https` links are opened. Anything else (`javascript:`, `file:`, `tel:`, custom app schemes, empty text, text that is not a link) is refused and nothing is launched. |
| LO-6 | Both `http` and `https` links are accepted. |

### Filter chips and listen buttons on Discography (DG-13 to DG-18, LB)

| ID | Requirement |
|----|-------------|
| DG-13 | Once playlists are shown, a row of chips appears: "All Playlists" first, then one chip per mood, labelled with its emoji and label. "All Playlists" starts selected. With no playlists there are no chips. |
| DG-14 | Tapping a mood chip shows only that mood's cards and selects the chip. |
| DG-15 | Tapping "All Playlists" shows every card again. |
| DG-16 | If a refresh removes the chosen mood, the page goes back to "All Playlists" instead of showing nothing. |
| DG-17 | Each chip is at least 44 x 44 to tap. |
| DG-18 | Each chip is announced as a button with its label, and the chosen one as selected. |
| LB-1 | Each playlist card shows one button per link, in order, labelled "Listen on" plus the platform. A playlist with no links shows none. |
| LB-2 | Tapping a button opens that link's address (app first, Safari second, per LO). |
| LB-3 | If the link cannot be opened, the page says "We couldn't open that link." |
| LB-4 | Each listen button is at least 44 x 44 to tap. |
| LB-5 | Each listen button is announced as a button with its label. |

Known gap: a screen reader hears "Listen on Spotify" without the playlist's name. Making the
spoken label include the playlist is part of the Phase 4 accessibility pass.

### Socials page (SO)

| ID | Requirement |
|----|-------------|
| SO-1 | Four buttons, top to bottom: Instagram, Spotify, SoundCloud, YouTube. |
| SO-2 | Each button opens its profile address (see below). |
| SO-3 | If a link cannot be opened, the page says "We couldn't open that link." |
| SO-4 | Each button is at least 44 x 44 to tap. |
| SO-5 | Each button is announced as a button with its label. |
| SO-6 | The page fits without layout errors on small and large phones, portrait and landscape. |

Profile addresses (from the website's social page; the YouTube one is changed from `http` to `https`):

| Platform | Address |
|----------|---------|
| Instagram | https://www.instagram.com/smilesessions_/ |
| Spotify | https://open.spotify.com/user/31wrzriqke3miyyn7vfdsmvzh7wi?si=06ce93ee57344489 |
| SoundCloud | https://soundcloud.com/smilesessions |
| YouTube | https://www.youtube.com/@Smile_Sessions |

The Socials page has no network step, so it has no Loading or Error state.

## Design

- `lib/models/mood.dart`: `Mood`, `moodsOf(playlists)`, `filterByMood(playlists, moodKey)`.
- `lib/services/link_opener.dart`: `UrlLauncher` (two small methods: open in the streaming app only, open in the browser),
  `PackageUrlLauncher` (real, uses `url_launcher`), and `LinkOpener` (the app-first, Safari-second logic and the
  http/https rule). Tests give `LinkOpener` a fake launcher.
- On iPhone the app attempt uses "external non-browser application" mode, which only succeeds when an app handles the
  link; the Safari attempt uses "external application" mode.
- `DiscographyScreen` and `SocialsScreen` take a `LinkOpener`. `MainShell` and `SmileSessionsApp` pass it down;
  the app builds the real one by default.
- Chips and cards sit inside the same scrolling list, so pull to refresh still works from anywhere on the page.
- Card keys count position in the shown list: `playlist-card-0` is the first card currently shown.
  Chip keys are `mood-chip-all` and `mood-chip-<moodKey>`. Listen buttons are `listen-<card>-<link>`.
  Social buttons are `social-instagram`, `social-spotify`, `social-soundcloud`, `social-youtube`.

## Out of scope for this step

- Reopening to the last page, the Error screen, and spoken labels that include the playlist (Phase 4).
- The 4.2.2 "collection of links" decision and App Review notes (Phase 4 scope, Phase 6).
