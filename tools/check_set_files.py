#!/usr/bin/env python3
"""Refuse a store set that carries a panel no config names.

The defect this exists for: en-US 08.png sat in the shipped set for two days. It was a
Settings panel from an earlier batch, it carried a device status bar, and the compositor
that writes the set does not produce it - seven English entries write 01 to 07. Nothing
was red, because every check asked whether the panels that exist are good and none asked
whether a panel exists that nothing makes. Art nobody can regenerate sits there looking
official for a year.

Three refusals, all of them about the set rather than about a picture:

  * a file in a store directory that the table does not write   (orphan)
  * a panel the table writes that is not on disk                (missing)
  * the same capture used for two panels                        (a caption with a lie)

And one that is about the table rather than the set: a capture the table names that the
harness does not write, which would make a panel from a picture that no longer exists.

Run: python3 tools/check_set_files.py
"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from store_frames import CAPTURES, FRAMES, ROOT  # noqa: E402

LOCALES = os.path.join(ROOT, "fastlane", "metadata", "android")


def expected_per_locale():
    counts = collections.Counter()
    out = {}
    for capture, _headline, locale, _lang in FRAMES:
        counts[locale] += 1
        out.setdefault(locale, set()).add("%02d.png" % counts[locale])
    return out


def main():
    problems = []

    captures = [f[0] for f in FRAMES]
    for capture, n in collections.Counter(captures).items():
        if n > 1:
            problems.append(
                "the table uses capture %s for %d panels: two panels of one screen are "
                "a caption with a lie on it" % (capture, n))
    for capture in captures:
        if not os.path.exists(os.path.join(CAPTURES, capture + ".png")):
            problems.append(
                "the table names capture %s and the harness does not write it" % capture)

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
                "%s/%s is in the set and the table does not write it" % (locale, extra))
        for missing in sorted(want - files):
            problems.append(
                "%s/%s is in the table and not in the set" % (locale, missing))

    for locale in sorted(expected):
        if locale not in on_disk:
            problems.append(
                "the table writes %s and there is no store directory for it" % locale)

    if problems:
        for p in problems:
            print("refused:", p)
        return 1
    total = sum(len(v) for v in expected.values())
    print("ok: %d panels across %d locales, every file named by the table"
          % (total, len(expected)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
