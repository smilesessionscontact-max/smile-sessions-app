# Feature spec: iOS Share button on playlists

Status: draft for build.
Tests: `test/services/share_message_test.dart`, `test/services/playlist_sharer_test.dart`,
`test/screens/discography_share_test.dart` (helpers in `test/helpers/share_fakes.dart`).
New package: `share_plus` (the standard Flutter package for the iOS share sheet).

## Why

- New user story, to be added to the Technical Spec (Section 3):
  **US-4** As a User, I want to use the iOS share sheet so that I can share content easily
  without leaving the screen.
- It also gives the app a native feature that is not just a link out, which helps with
  App Review guideline 4.2.2 (see the risks in the Technical Spec, Section 10).

## Decisions (from the owner)

- Each playlist card gets a Share button. Nothing else in the app shares (no app-level share yet).
- What is shared: the playlist title, a short line (the description) and all of its listen
  links, so a friend can open whichever platform they use.

## Behavior

### The message (SH-1)

For one playlist, the shared text is:

```
<title> on Smile Sessions: <description>

<platform>: <url>
<platform>: <url>
```

| ID | Requirement |
|----|-------------|
| SH-1a | The first line is the title, then " on Smile Sessions", then ": " and the description. Then a blank line, then one line per link as "Platform: address", in the playlist's order. |
| SH-1b | With no description, the first line is just "<title> on Smile Sessions" (no colon). |
| SH-1c | Only web links (http or https, with a host) are included. Others, such as "#", are left out. Spaces around a link are trimmed. |
| SH-1d | With no usable links the message is only the first line (no blank line or trailing space). |

### Sharing (SH-2)

| ID | Requirement |
|----|-------------|
| SH-2a | Sharing a playlist opens the share sheet once, with the message above, and the title as the subject. It also passes the on-screen position of the Share button, so on iPad the sheet appears next to it. |
| SH-2b | It reports success (true) when the share sheet opened. Cancelling the sheet is not a failure. |
| SH-2c | It reports failure (false), and does not throw, if the share sheet cannot open. |

### On the Discography page (SH-3 to SH-6)

| ID | Requirement |
|----|-------------|
| SH-3a | Every playlist card has a Share button, including a playlist with no listen links. Key: `share-<card number>`, the same numbering as the Listen buttons. |
| SH-3b | The button is at least 44 x 44 and is announced as a button named "Share <playlist title>". |
| SH-3c | The visible text is "Share". |
| SH-4a | Tapping Share on a card shares that playlist's message and title. |
| SH-4b | Each card shares its own playlist (not another card's) and does not open any link. |
| SH-4c | The position passed to the share sheet is the Share button's own rectangle. |
| SH-4d | With a mood filter on, the card numbers follow what is shown, so the first visible card shares its own playlist. |
| SH-5a | If the share sheet cannot open, the listener sees "We couldn't open sharing." and nothing crashes. |
| SH-5b | A successful share shows no message. |
| SH-6 | Works in the real app flow: open the app (saved page Discography), tap Share, and the share sheet is asked to open. |

## Design notes

- `lib/services/share_launcher.dart`: `ShareLauncher` (one method,
  `share(text, {subject, origin})`) and `PackageShareLauncher`, which calls `share_plus`.
  Same small-interface pattern as `UrlLauncher`.
- `lib/services/playlist_sharer.dart`: `shareMessage(Playlist)` and
  `PlaylistSharer(launcher:).share(playlist, {origin})` returning true or false.
- `lib/widgets/share_playlist.dart`: tells the listener when sharing fails (like `open_link.dart`).
- `PlaylistCard` gets `onShare`; the Share button sits with the Listen buttons.
- `DiscographyScreen`, `MainShell` and `SmileSessionsApp` get an optional `sharer`
  (default is the real one), so existing tests do not change.
- The app is built for iPhone and iPad (device family 1,2), and App Review tests on iPad,
  so the sheet must not crash there. `share_plus` 13.3 avoids the iPad exceptions, and we
  also pass the button position.

## Manual checks (real device or simulator)

| ID | Check |
|----|-------|
| MT-21 | iPhone: tap Share on a card. The iOS share sheet slides up over the app. Choosing Messages shows the title, description and all three links. Cancelling returns to the same place on the page. |
| MT-22 | iPad (or iPad simulator): the share sheet appears next to the Share button and nothing crashes. |
| MT-23 | Landscape and the largest text size: the Share button is fully visible and can be tapped. |

## Out of scope

- Sharing the app itself (no App Store link exists yet).
- Choosing which link to share, or sharing a screenshot or image.
