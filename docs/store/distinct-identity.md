# Distinct store identity — asvabprep

Purpose: avoid Google Play repetitive-content and Apple Guideline 4.3
(spam / similar apps) risk versus sibling exam apps. Metadata/docs
only; no app code, no store publish or submit in this change.

## Names (all within 30 characters)

| Locale | Before (Play title / iOS name) | After |
| --- | --- | --- |
| en-US | ASVAB Prep 2027: Practice Test / ASVAB Prep 2027 | ASVAB Prep Enlist Path 2027 (27) |
| ar | ASVAB Prep 2027: اختبار تدريبي / ASVAB Prep 2027 | ASVAB Prep 2027 طريق التجنيد (28) |
| es | ASVAB Prep 2027: Examen / ASVAB Prep 2027 | ASVAB Prep Ruta Militar 2027 (28) |

iOS subtitles: en "Military entry practice test" (28, was
"Practice test + timed mock"), ar "اختبار دخول عسكري بوقت" (22),
es "Ingreso militar + simulacro" (27). The generic
"Prep 2027: Practice Test" pattern is removed; the exam keyword
ASVAB stays for search, with a military-entry brand descriptor
(Enlist Path / طريق التجنيد / Ruta Militar) that sibling nursing,
project-management, real-estate, English, and college apps do not use.

## Disclaimer

Every locale description on Play and iOS (en-US, ar, es) states the
app is independent, questions are original, it is not affiliated
with or endorsed by the U.S. Department of Defense or any branch of
the armed forces, it is not official exam material, and the ASVAB
name is used only to say which test the app helps users study for.
`docs/store/app-review-notes.txt` states the same plus the distinct
audience/content versus sibling apps.

## Visual identity in repo (verified on main before this change)

- Play en-US: 8 phone screenshots + 1 feature graphic under
  `fastlane/metadata/android/en-US/images/` (military identity,
  merged in PR #19).
- Icon: `assets/icon/icon.png` + `icon_foreground.png`, Android
  mipmaps (5 densities), iOS AppIcon set incl. 1024x1024.
- Gaps (not fixed here, asset work): no ar/es Play screenshots or
  feature graphic in repo, and no iOS screenshots in repo. Do not
  reuse sibling-app screenshots; localized military sets are still
  needed before store submission if those locales are submitted
  with localized images.

Latin digits only. No phone number is shown in this metadata.
