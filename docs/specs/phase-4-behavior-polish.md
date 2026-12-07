# Feature spec: behavior and polish (Phase 4)

Status: draft for build.
Tests: `test/services/last_page_store_test.dart`, `test/services/error_reporter_test.dart`,
`test/screens/error_screen_test.dart`, `test/accessibility/text_scale_test.dart`,
`test/config/ios_config_test.dart`, and additions to `test/screens/main_shell_test.dart`,
`test/widget_test.dart` and `test/screens/discography_filters_test.dart` (LB-5).

## Decisions (from the owner)

- The full-screen Error page appears for unexpected app errors. The Discography tab keeps its
  own gentler message for connection problems.
- The app icon is the Smile Sessions logo on a pale sky blue background (the app's "mist" color),
  because Apple rejects icons with transparent areas.
- The home-screen name becomes "Smile Sessions", and the minimum iOS version becomes 16 to
  match the Technical Spec.

## Why

- Technical Spec, Section 6 "Mobile behavior": the app saves the last page the user left off on and
  reopens to it on every launch; tap targets of at least 44px; vertical and horizontal orientation.
- Technical Spec, Section 6 "Primary flow": the first launch goes to Home, later launches go to the page
  the user last left off on (FR-7).
- Technical Spec, Section 6 screens: an Error screen notifies the user of an error or downtime.
- Technical Spec, Sections 3 and 7: accessibility (WCAG 2.1 AA, screen reader, text size), iOS 16+,
  and identifying the app from the iPhone home screen (US-3, FR-1, FR-2).
- Build Plan, Phase 4: last page, Error page, both orientations, 44px tap targets, accessibility
  labels, text size support, app icon.

## Behavior

### Remembering the last page (LP, NV-11 to NV-13, AP-5 to AP-10)

| ID | Requirement |
|----|-------------|
| LP-1 | With nothing saved, reading the last page gives nothing. |
| LP-2 | The saved page number is read back, and saving again replaces it. |
| LP-3 | A saved value that is not one of the three pages is treated as nothing saved. |
| NV-11 | The main shell can start on any of its three tabs (Home, Discography, Socials), showing that page with that tab selected. |
| NV-12 | The shell reports each tab change, with the new tab's number (Home 0, Discography 1, Socials 2). Tapping the tab that is already selected reports nothing. |
| NV-13 | Home's buttons switch tabs and report the new tab the same way. |
| AP-5 | On the first launch (nothing saved), the app opens Home. |
| AP-6 | With the Discography tab saved, the loading screen still shows first, then the app opens on Discography with its tab selected. |
| AP-7 | With the Socials tab saved, the app opens on Socials. |
| AP-8 | Changing tab saves the new tab. |
| AP-9 | If reading the saved page fails, the app opens Home. |
| AP-10 | If saving fails, tab changes still work. |

The saved value is a tab number, not anything about the listener.

### Error screen (ER)

| ID | Requirement |
|----|-------------|
| ER-1a | The Error screen says "Something went wrong", gives a short explanation, and has a "Try again" button. |
| ER-1b | The Try again button is at least 44 x 44 and is announced as a button. |
| ER-2 | Tapping Try again does what the screen was told to do (retry). |
| ER-3a | When an unexpected error is reported, the app shows the Error screen in place of the page the user was on. |
| ER-3b | Tapping Try again hides the Error screen and the user is back on the same page as before. |
| ER-4a | The error reporter remembers that an error was reported, tells listeners when it changes, and can be cleared. |
| ER-4b | Known harmless layout warnings ("A RenderFlex overflowed ...") are ignored, so they never trigger the Error screen. |

`main.dart` sends uncaught errors to the reporter. That wiring is checked by hand (see manual checks).

### Accessibility (AC, TS)

| ID | Requirement |
|----|-------------|
| LB-5 (changed) | Each listen button is announced as a button with the label "Listen on <platform>, <playlist title>", so a screen reader user can tell playlists apart. The visible text stays "Listen on <platform>". |
| TS-1 to TS-4 | With text enlarged to 150% and to 200%, all three tabs fit without layout errors on a small portrait phone (375 x 667) and a small landscape phone (667 x 375). |
| TS-5 | The Error screen fits at 200% text on a small landscape phone. |
| TS-6 | The loading screen fits at 200% text on a small landscape phone. |

### Project settings and icon (CF)

| ID | Requirement |
|----|-------------|
| CF-1 | The name under the app icon on the home screen is "Smile Sessions". |
| CF-2 | The minimum iOS version is 16. |
| CF-3 | No app icon file has a transparency channel. |
| CF-4 | Every icon file is the pixel size its name says (for example `Icon-App-60x60@3x.png` is 180 x 180). |
| CF-5 | The iPhone app supports portrait and both landscape orientations. |

## Design

- `lib/services/last_page_store.dart`: `LastPageStore` (read and write a tab number) and
  `SharedPreferencesLastPageStore` (key `last_page_v1`; reads outside 0 to 2 give nothing).
- `MainShell` gets `initialIndex` (default 0) and `onTabChanged`. `SmileSessionsApp` reads the saved page
  while the loading screen shows, opens the shell on it, and saves every change. Failures are ignored.
- `lib/services/error_reporter.dart`: `ErrorReporter` (a change notifier with `report`, `clear`, `hasError`).
  `SmileSessionsApp` takes one (it makes one if none is given). While it has an error, the page the user was
  on is kept alive but hidden, and `ErrorScreen` is shown on top.
- `lib/screens/error_screen.dart`: `ErrorScreen(onRetry: ...)`, key `error-screen`, button key `error-retry`.
- `main.dart` creates the reporter and sends uncaught errors to it.
- The listen button's spoken label is set on its text, which keeps its tap behavior and button role.
- The icon is the 1024 x 1024 logo flattened onto the mist color, saved at every size iOS needs, with no
  alpha channel. Display name and iOS version are changed in the iOS project files.

## Known limits and risks

- The app icon's look, the home-screen name, and the Error screen wiring from `main.dart` are checked by hand.
- App Store guideline 4.2.2 (apps that are mostly links): the mood filter, saved last page, pull to refresh,
  offline copy and Error screen are the app-like features to describe in the App Review notes (Phase 6).

## Out of scope for this step

- Privacy policy, App Store listing, TestFlight (Phase 6).
- Analytics (decide before Phase 5).
