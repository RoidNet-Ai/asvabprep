#!/usr/bin/env python3
"""Refuse a store set that carries a panel no config names, or a caption that
points at a screen its picture is not.

The defects this exists for, all found on 25 December in one set:

  * en-US 08.png sat in the shipped set for two days. It was a Settings panel
    from an earlier batch, the compositor never writes it, and nothing was red:
    every check asked whether the panels that exist are good, none asked whether
    a panel exists that nothing makes.
  * ar 01/02 were the same screen under two different captions, and so were
    ar 03/04 - two pictures of one screen, each with a caption that could only be
    true of one of them.
  * en 03 carried "Tap a station, see its questions" over a question screen.

Four refusals:

  orphan            a file in a store directory the table does not write
  missing           a panel the table writes that is not on disk
  repeated_picture  two panels drawn from captures with identical bytes
  wrong_screen      a caption that directs the reader at a screen family the
                    capture is not (an imperative - tap, open - plus a word for
                    another screen)

The blind spot, stated rather than hidden: a caption that directs the reader at
the screen they are already on ("Tap a question to open it" over a question) is
not caught. Catching that needs a reader, and pretending a rule covers it would
be the same failure as a check that cannot fail.

Run: python3 tools/check_set_files.py
"""
import collections
import hashlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frames_table import CAPTURES, FRAMES, ROOT  # noqa: E402

LOCALES = os.path.join(ROOT, "fastlane", "metadata", "android")

# An instruction to go somewhere, in the three languages the set is shot in.
IMPERATIVE = ("tap", "open", "toca", "abre", "اضغط", "افتح")

# What each screen family is called in a caption. Only used to catch a caption
# that sends the reader to a different screen than the one under it.
FAMILIES = {
    "question": ("question", "questions", "answer", "answers", "choice",
                 "choices", "pregunta", "preguntas", "opciones", "سؤال",
                 "أسئلة", "خيارات", "إجابة", "إجابات"),
    "route": ("station", "stations", "route", "sections", "estación",
              "estaciones", "ruta", "secciones", "محطة", "محطات", "أقسام"),
    "answer": ("explained", "explanation", "explicada", "explicación",
               "مشروحة", "شرح"),
    "home": ("mission", "misión", "مهمتك"),
    "settings": ("settings", "language", "ajustes", "idioma", "الإعدادات",
                 "اللغة"),
    "review": ("review", "mistakes", "repaso", "errores", "مراجعة"),
}


def capture_family(capture):
    """Which screen a capture is, from the name the harness gives it."""
    c = capture.lower()
    if "answer" in c:
        return "answer"
    if "review" in c:
        return "review"
    if "settings" in c:
        return "settings"
    if "home" in c:
        return "home"
    # en_other0 and en_other1 are the first question of another station, not a
    # briefing: the name says "other", the picture says question.
    if "question" in c or "other" in c:
        return "question"
    return None


def families_in(text):
    low = text.lower()
    return {fam for fam, words in FAMILIES.items()
            if any(w in low for w in words)}


def expected_per_locale():
    counts = collections.Counter()
    out = {}
    for capture, _headline, locale, _lang in FRAMES:
        counts[locale] += 1
        out.setdefault(locale, set()).add("%02d.png" % counts[locale])
    return out


def check_table():
    problems = []
    captures = [f[0] for f in FRAMES]

    for capture, n in collections.Counter(captures).items():
        if n > 1:
            problems.append(
                "the table uses capture %s for %d panels: two panels of one "
                "screen are a caption with a lie on it" % (capture, n))

    digests = {}
    for capture in captures:
        path = os.path.join(CAPTURES, capture + ".png")
        if not os.path.exists(path):
            problems.append(
                "the table names capture %s and the harness does not write it"
                % capture)
            continue
        h = hashlib.sha256(open(path, "rb").read()).hexdigest()
        if h in digests:
            problems.append(
                "%s and %s are the same picture: a tap that landed nowhere "
                "became a second panel" % (digests[h], capture))
        digests[h] = capture

    for capture, headline, locale, _lang in FRAMES:
        fam = capture_family(capture)
        if fam is None:
            problems.append(
                "capture %s is not a screen this check recognises; name it "
                "after the screen it shows" % capture)
            continue
        low = headline.lower()
        if not any(w in low for w in IMPERATIVE):
            continue
        others = families_in(headline) - {fam}
        if others:
            problems.append(
                "%s/%s: the caption sends the reader to the %s screen and the "
                "picture is the %s screen"
                % (locale, capture, ", ".join(sorted(others)), fam))
    return problems


def check_files():
    problems = []
    expected = expected_per_locale()
    on_disk = {}
    for locale in sorted(os.listdir(LOCALES)):
        d = os.path.join(LOCALES, locale, "images", "phoneScreenshots")
        if not os.path.isdir(d):
            continue
        files = {f for f in os.listdir(d) if f.lower().endswith(".png")}
        on_disk[locale] = files
        want = expected.get(locale, set())
        for extra in sorted(files - want):
            problems.append(
                "%s/%s is in the set and the table does not write it"
                % (locale, extra))
        for missing in sorted(want - files):
            problems.append(
                "%s/%s is in the table and not in the set" % (locale, missing))
    for locale in sorted(expected):
        if locale not in on_disk:
            problems.append(
                "the table writes %s and there is no store directory for it"
                % locale)
    return problems


def selftest():
    """Prove each refusal fires, on a table built to trip it.

    A check that has never been seen refusing is not a check. Each case below
    swaps the module's table for a fixture and requires the named refusal.
    """
    global FRAMES, CAPTURES
    real_frames, real_captures = FRAMES, CAPTURES
    ok = True
    try:
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            CAPTURES = d
            # two captures with identical bytes, one with different bytes
            for name, body in (("en_home", b"one"), ("en_question", b"two"),
                               ("en_other0", b"one")):
                open(os.path.join(d, name + ".png"), "wb").write(body)
            cases = [
                ("clean", [("en_home", "Your mission: pass the ASVAB", "x", "en")], None),
                ("repeated_picture", [("en_home", "a", "x", "en"),
                                      ("en_other0", "b", "x", "en")],
                 "same picture"),
                ("wrong_screen", [("en_question", "Tap a station, see its questions", "x", "en")],
                 "sends the reader to the route screen"),
                ("count_is_not_a_screen", [("en_question", "1104 questions across 9 sections", "x", "en")],
                 None),
            ]
            for name, frames, want in cases:
                FRAMES = frames
                got = check_table()
                good = (not got) if want is None else any(want in g for g in got)
                ok = ok and good
                print("  %s  %s: %s" % ("PASS" if good else "FAIL", name,
                                        got or "clean"))
    finally:
        FRAMES, CAPTURES = real_frames, real_captures
    print("selftest", "passed" if ok else "FAILED")
    return 0 if ok else 1


def main():
    if "--selftest" in sys.argv:
        return selftest()
    problems = check_table() + check_files()
    if problems:
        for p in problems:
            print("refused:", p)
        return 1
    total = sum(len(v) for v in expected_per_locale().values())
    print("ok: %d panels across %d locales, every file named by the table"
          % (total, len(expected_per_locale())))
    return 0


if __name__ == "__main__":
    sys.exit(main())
