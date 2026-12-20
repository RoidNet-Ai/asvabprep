# How a capture harness has to load fonts here

There is no capture harness committed in this repo; the store frames are
rendered outside it. This note is what a harness needs, from a render done on
2026-12-20.

## The two fonts

- `Almarai`, the family the theme names (`ThemeData(fontFamily: 'Almarai')`),
  from `assets/fonts/Almarai-Regular.ttf` and `Almarai-Bold.ttf`. Register
  both under the family name `Almarai`, or every Arabic glyph is a box.
- `MaterialIcons` from
  `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf`.
  `flutter test` sets `FLUTTER_ROOT`; a script outside it does not.

## The trap

`fontFamily` on the theme does not reach every text style. These set their own
and name no family, so they fall back to the test renderer's solid-block font:

- `appBarTheme.titleTextStyle` in `lib/app.dart`
- the `textStyle` in `filledButtonTheme` and `outlinedButtonTheme`

A frame can look correct in body text and show the app bar title and every
button label as boxes. A harness that builds the tree itself has to pin the
family on those three styles, or use the app's own theme and accept that the
styles above still need it.

A guard that walks every `Text` and fails when the resolved family is not the
loaded one is the cheap way to catch this; without it a wrong font path
produces a green run and unusable frames.

## The state to capture

Seed `pro_cached: false`. A paid state in a frame advertises a screen a reader
cannot reach, and the app now only announces one when the store is configured
and the entitlement check has settled (`BillingState.paidVerified`), so a
seeded flag alone no longer produces one either.
