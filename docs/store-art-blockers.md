# What blocks asvabprep's store art

Three app-level items, written as one list so the batch is one commit. None of
them is a harness or composer problem: the frames cannot be regenerated
cleanly until these change, and two of them are visible on the phone today.

## 1. Free wording in the app's strings

The owner's rule for this batch is no free or price wording in any store image,
and that includes the app screen inside the frame. These strings print it.

| File | Line | String |
| --- | --- | --- |
| lib/l10n/app_en.arb | 8 | `"freeOf": "{free} of {total} free"` |
| lib/l10n/app_en.arb | 112 | `"freeQuestions": "{count} free questions"` |
| lib/l10n/app_en.arb | 140 | `"tapQuestion": "Tap a free question to open it. A locked question needs Pro or a video."` |
| lib/l10n/app_en.arb | 142 | `"freeTag": "FREE"` |
| lib/l10n/app_en.arb | 55 | `"onboarding2Body": "Tap any free question to open it. ..."` |
| lib/l10n/app_en.arb | 56 | `"onboarding3Title": "Start free, earn your rank"` |
| lib/l10n/app_en.arb | 57 | `"onboarding3Body": "A big free part in every station. ..."` |
| lib/l10n/app_en.arb | 81 | `"paywallSub": "All questions in every section, timed mocks, and no ads. Explanations stay free for everyone."` |

Rendered at:
- lib/features/home/home_page.dart:314 - the station row, `freeOf(open, total)` plus `lockedCount(locked)`.
- lib/features/section/section_page.dart:74 - the same row on the station screen.
- lib/features/section/section_page.dart:241 - `freeTag`, the FREE badge on each question row.

Locales: app_en.arb has 11 lines matching "free", app_ar.arb and app_es.arb
have 6 each. All three files need the same edit, and the generated
lib/l10n/app_localizations_*.dart files follow from `flutter gen-l10n`.

## 2. The count: the art says eight stations, the app has nine

- The app is current: lib/l10n/app_en.arb:53 says "9 stations: arithmetic, math, words, reading, science, mechanical, electronics, auto and shop."
- The committed frame 06 was captured when it said "8 stations: ... electronics and auto", so the frame is stale and must be re-captured.
- The committed frame 02's designed caption says "8 stations. One clear route." That caption is art, not app: it is ours to rewrite, and it should say nine or say nothing countable.

## 3. Every text style in lib/app.dart that sets size, weight and colour without a family

ONE CAUSE, THREE KNOWN SITES. lib/app.dart sets the theme's fontFamily to
'Almarai' (line 40), but three places build their own TextStyle without a
family, and a style built that way does not inherit the theme's:

- a ButtonStyle textStyle replaces the inherited style outright;
- an AppBarTheme titleTextStyle does the same for the title.

So the labels and titles are drawn in the platform default - Roboto on a phone
- while everything around them is Almarai. The fourth site is whatever nobody
has opened yet: this list is three places someone happened to capture, not a
proof that there are three. Fixing two and stopping leaves the third.

| File | Line | Entry |
| --- | --- | --- |
| lib/app.dart | 44-48 | appBarTheme `titleTextStyle` - `TextStyle(color, fontSize: 21, fontWeight: w900, letterSpacing: 0.4)`, no family |
| lib/app.dart | 63-65 | filledButtonTheme `TextStyle(fontSize: 17, fontWeight: bold)` |
| lib/app.dart | 77-79 | outlinedButtonTheme `TextStyle(fontSize: 16, fontWeight: bold)` |

The app bar title is the same defect and it is the one that shows in every
frame with a titled screen: "Settings" draws as a filled rectangle in a
capture, and on a phone it is Roboto against Almarai everywhere else.

On a phone a null family resolves to the platform default, so every filled and
outlined button label is drawn in Roboto while everything around it is Almarai.
It is visible in the committed art - the Next button on frame 06 is a
grotesque, the rest is Almarai - and in a capture it is worse: the test font
paints each glyph as a box, which is why frame 06 cannot be re-captured yet.

The fix is `fontFamily: 'Almarai'` on both textStyles.

## 4. The status bar, which is a capture gap and not an app change

The committed art was captured from a device, so every frame carries the OS
status bar - clock at the left, wifi and battery at the right, ink between
y 29 and y 68 of the 680x1508 screen area. A headless capture has none, and
that difference alone moves every row in the frame.

DECISION: the composer draws it. One place assembles the frames, so one place
owns the chrome; the capture harness keeps capturing the app and nothing else.
A set where half the frames carry a status bar and half do not looks like two
apps, and frames 01 to 03 cannot be re-captured at all, so removing the bar
from the whole set is not available.

Not implemented yet. It belongs in compose_store_frames.py as a fixed template
drawn into the screen area before the capture is pasted, so every frame agrees
to the pixel.

## What is not blocked

- Frames 04 and 05 compose today from the committed screens with rewritten
  captions ("Tap a question to open it", "Every answer explained"), both inside
  the composer's tolerance.
- Frame 07 was removed: it showed the paywall in its error state ("Plans are
  not available right now") and its caption said "165 free questions to start".
