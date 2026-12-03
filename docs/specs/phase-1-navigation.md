# Feature spec: bottom navigation (Phase 1)

Status: draft for build. Tests: `test/screens/main_shell_test.dart`, plus updated
`test/screens/home_screen_test.dart` (HM-5, HM-6) and `test/widget_test.dart` (AP-4).

## Why

Technical Spec, Section 6, Mobile behavior:

- Thumb-zone ergonomics: the user can move through the app one-handed, mostly
  with the lower and middle of the screen.
- Tap targets are at least 44px.
- Works in vertical and horizontal orientation.
- Moving between pages takes well under a second.

Technical Spec, Section 6, Primary flow: from Home the user can go to Discography
and Socials, and can return to Home from either.

Build Plan, Phase 1: "Thumb-friendly navigation at the bottom of the screen" and
"You can move between the three pages."

## Behavior

| ID | Requirement |
|----|-------------|
| NV-1 | A bar at the bottom of the screen shows three tabs with the labels Home, Discography and Socials, in that order. |
| NV-2 | After the loading screen the app shows Home with the Home tab selected. |
| NV-3 | Tapping a tab shows that page and hides the other two. The selected tab matches the page shown. Tapping Home from Discography or Socials returns to Home. |
| NV-4 | On Home, "See the Playlists" and "Browse the Discography" switch to the Discography tab, and "Follow Along" switches to the Socials tab. The bar updates to match. |
| NV-5 | Each tab is at least 44 x 44 to tap. |
| NV-6 | Each tab is announced to screen readers as a button with its label, and the selected tab is announced as selected. |
| NV-7 | The bar fits without layout errors on small and large phones, portrait and landscape, on all three tabs. |
| NV-7b | The bar sits at the bottom edge of the screen (thumb zone). |
| NV-8 | Home keeps its scroll position when the user leaves it and comes back. |
| NV-9 | Discography and Socials show no Back arrow. The bar is the way back. |
| NV-10 | A tab change shows the new page within 1 second. |

## Design

- New `MainShell` screen (`lib/screens/main_shell.dart`) owns the bar and the
  three pages. Pages are kept alive side by side (IndexedStack) so Home keeps its
  scroll position (NV-8) and switching is instant (NV-10).
- The bar has the key `main-nav`.
- `HomeScreen` no longer navigates by itself. It takes two callbacks,
  `onOpenDiscography` and `onOpenSocials`, which `MainShell` wires to tab changes.
- `SmileSessionsApp` goes from the loading screen to `MainShell` instead of
  straight to `HomeScreen`.
- The loading screen is still replaced, not pushed, so the user cannot go back
  to it (AP-3).
- Tab icons are decorative. The label is what identifies each tab.

## Changes to existing tests

| Test | Change |
|------|--------|
| HM-5, HM-6 | Home's buttons now call a callback instead of opening a page. The page change itself is checked by NV-4. |
| HM-7, HM-8 | Retired. "Back to Home" is now the Home tab (NV-3) and there is no Back arrow (NV-9). |
| AP-4 (new) | After loading, the app shows Home with the bottom bar. |

## Out of scope for this step

- Remembering the last page across launches (FR-7, Phase 4).
- The real Discography and Socials content (Phases 2 and 3).
- A separate Error screen (Phase 4).
