# Arabic notes - ASVAB Prep

Read this before adding or changing an Arabic string in this app.

## What an audit found (20 December 2026)

Strings changed: 2 - 1 wrong name, 1 in the support message.

`mistakes` read "مراجعة ما بعد التدريب" for "After-action review". This app is
built on a military metaphor and keeps it everywhere else - المهمة, المحطة,
إحاطة المحطة, مسارك نحو التجنيد - so the one screen that reviews what went wrong
called it a training review while every other screen called the exercise a
mission. Now مراجعة ما بعد المهمة.

The prefilled WhatsApp message in `lib/core/config/app_config.dart` carried the
fleet's boilerplate defect: "خدمات تطوير التطبيقات مخصصة" strands the adjective at
the end of the sentence with nothing to agree with, and "أنا قادم من تطبيق" is a
calque of "I am coming from the app". Now أتواصل معكم من تطبيق (X) وأرغب في
الاستفسار عن خدمات تطوير التطبيقات المخصصة. The same sentence is in at least five
apps in this fleet; it is per-app boilerplate, not a shared table.

Nothing else was changed. The exam copy is careful and stays careful in Arabic:
the disclaimer says the questions are original practice material, not official,
not affiliated with the U.S. Department of Defense, and that the questions
themselves are in English - all four claims are in the Arabic.

## How much was looked at

`app_en.arb` and `app_ar.arb` have the same 78 keys; the pair was taken by key and
all 78 were read. The Arabic outside the ARB is the support-message boilerplate in
app_config.dart and the settings section's labels in roidnet_settings_section.dart;
both read. The questions are English by design, so there is no Arabic content
layer to sample here - which is why this is the smallest of the exam set: 78 keys,
complete, nothing sampled.

Digits: the ARB writes Latin digits in Arabic text ({count} سؤالًا, +10 أسئلة,
9 محطات), matching the owner's rule of 15 December 2026.

## The three cross-string checks

One word for two things: none found. One thing with two names: the after-action
screen, above. Register: consistent - the military vocabulary is deliberate and
used the same way on every screen, and there is no dialect.

## Gates

Run here: Flutter 3.50.3, `flutter analyze` one info (a pre-existing lint in
mission_ui.dart, not this change), `flutter test` 24 of 24. `flutter gen-l10n`
regenerated the Dart from the ARB; those generated files are not tracked in this
repo, so only the ARB commits.
