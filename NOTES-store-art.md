# Store art: where this stopped

The App Store search creative (3840x2560) for this app is not made yet. Nothing
was changed in this repo.

## Next step

1. Get the app's screens. There are captures in `store/` and a harness in
   `test/`; check what shape they are in and whether they run off the original
   machine before building anything on them.
2. Build one panel per locale at
   `fastlane/screenshots/<locale>/designed/search-3840x2560.png`: the app's
   name line, its promise as the headline, a short feature line, and three
   phones with the middle one raised.
3. Use the app's own screens only: no paywall, no price, no free-tier screen,
   Latin digits only, nothing clipped or covered.
4. Look at every panel before pushing it, and open the top corner of each new
   capture to check for a debug banner.

The shape to copy is the quitvaping set (branch `art/search-3840x2560`,
`fastlane/screenshots/<locale>/designed/`).

## Home is permanently out of the set

The home screen's own text reads "383 free questions • 1104 questions in all",
in the mission card's content-desc. The fleet rule bans the word in any image,
including inside the screen the frame shows, so home can never appear in a frame
for this app. It is not a wording problem to be fixed by cropping or by a
caption: the number and the word are the screen. Use the next strongest screen
instead. Do not reopen this.

The result screen is a separate gap: no language reached it in run 51207454107,
so the set has no result frame yet and the walk to it has to be written, not
waited for.
