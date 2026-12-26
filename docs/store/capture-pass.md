# The capture pass for this app's store art

Written 26 December 2026, from a run that shot the set on a machine with
Flutter 3.50.3 - the version `.github/workflows/store_frames.yml` pins.

## What shoots what

`test/store_capture_test.dart` renders the real widget tree through
`flutter test --update-goldens` and writes `test/frames/<pass>_<locale>_<n>_<screen>.png`.
No emulator, no imagined screen: every capture is the app's own build drawing
that screen.

| pass | window (physical px) | ratio | ships as |
| --- | --- | --- | --- |
| `play` | 1170x2080 | 0.5625 | 1080x1920 Play phone frame |
| `apple` | 1170x2900 | 0.4034 | 1290x2796 Apple 6.9-inch frame |

Two numbers are in play and they are not the same number: the capture window is
the size the widget test shoots at, the shipped frame is the size of the PNG the
store gets. The composer cuts the frame from the capture.

The two passes exist because the shipped canvases have different ratios. A
single window would crop the Play frame to a shape the store's own rule (longest
side at most twice the shortest) refuses, which is exactly how the three
committed es-419 frames ended up at 1290x2796 on a Play page.

Every capture in a pass is a different screen. 16 screens per language:
three onboarding pages, home, three station briefings, five question screens
across three stations, two explanations (correct and wrong), and the timed
mock. `test/store_capture_test.dart` fails rather than skipping when a control
it needs is missing, so a half-set cannot look like a set.

## What may not go in a frame

- **Home and the station briefing are captured but not usable as store art.**
  Both carry commercial wording: home shows "383 free questions", "Go Pro" and
  "69 of 198 free • 129 locked"; the briefing repeats the free/locked counts,
  "Watch a video, open +10 questions" and a FREE tag per row. Her checklist's
  first item refuses price, "free", paywall and discount wording, including
  wording inside the photographed screen.
- Settings is captured nowhere: the brief says no Settings screen appears.
- The eligible screens are the three onboarding pages, the question screens, the
  two explanation states and the timed mock - 12 of the 16, which covers the 10
  Apple frames and the 8 Play frames a language needs without repeating one.

## Airplane mode: which path needs it

Two capture paths exist in this repo and only one of them can reach a network:

- **The widget-test harness (this one).** No network at all: `flutter_test`
  blocks HTTP, and `AdsInit.start()` is called from `lib/main.dart`, which this
  test never runs. No ad SDK can load, so no ad can own the screen. Adding an
  airplane-mode gate here would be a gate on nothing.
- **The device path** (`tool/raw_captures.sh`, driven by
  `.github/workflows/raw_captures.yml`). This builds a release APK and drives a
  real emulator, so the ad SDK has a network and can fetch an app-open ad that
  covers the screen. It sets airplane mode before the walk and must assert the
  set took - a failed `adb shell cmd connectivity airplane-mode enable` was
  silent until 26 December, when a sibling app's fourteen consecutive red runs
  were an AdActivity owning the screen.

## One thing about committing this work

`git add -A` on a capture run sweeps in every generated file the build touched
as well as the work: the first attempt at this branch carried 1,428 lines of
`lib/l10n/app_localizations*.dart`, which are generated at `flutter pub get`,
are not tracked on main, and have nothing to do with the frames. Stage the paths
you mean - the harness, the captures, the docs - and check `git show --stat`
before pushing. A delivery branch is read as a file list, and a list full of
generated code hides the actual work.

## Tablets

There is no tablet layout in this app: no `LayoutBuilder`, no breakpoint, no
max-width container, no grid. On a 1600x2560 or 2064x2752 canvas the same
logical sizes stretch across the full width, which her checklist refuses as a
stretched phone layout. `store/tablet-probe/` holds the two pictures that say
so. Tablet sets are therefore not produced, rather than produced by stretching
a phone frame to fill a count.
