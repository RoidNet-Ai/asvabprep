# asvabprep store set: what this is, and why there is no tablet set

Shot from the release APK on a real Android emulator by
`tool/store_shots.sh`, driven by `workflow_dispatch` on
`.github/workflows/store_shots.yml`. Nothing here is a widget test, a mock
screen or a frame assembled by hand: the app is installed, launched, and walked
by taps on what it draws.

## Phone only

There is no tablet set for this app. That is a decision, not an omission.

On the 2048x2732 AVD, Android's launcher draws a taskbar along the bottom of the
display. It is the launcher's own window rather than a system bar, so:

- `settings put global enable_taskbar 0` and the navbar overlay settings do not
  remove it,
- killing the launcher process that owns it does not remove it (it comes back
  with the launcher),
- `policy_control immersive.full=*` does not cover it, because immersive hides
  system bars and this is not one.

The result was 120px of another application's interface across the bottom of
every tablet frame, which the bottom gate correctly refused. The alternatives
were a density change that would alter the apparent text size of every frame, or
shipping a frame with someone else's UI in it. Neither is a frame of this app, so
the set is phone only until the AVD can produce a clean full-height tablet
display.

## No device chrome

The harness sets `policy_control immersive.full=*` before it captures, so the
frames carry neither the status bar nor the navigation bar. Two frames of the
same screen that disagree about what time it is, are a visible defect in a store
listing.

## English only

The exam is English and the question bank is English. A translated frame would
show English questions under a translated interface, which teaches the wrong
thing for a US military entrance test. `langs=en` is the only value this app
should be dispatched with until rationales exist in another language.

## The result frame is the mock's

The drill does not end on a score screen on this build: after all 69 questions,
with the drill's own Finish tapped, the walk lands on a screen whose dump
carries no text and no "Your score". The timed mock exam does have a score
screen, and that is the result frame in this set. The drill frame in the set is
a question with its answer plates, which is what the drill actually shows.
