#!/usr/bin/env python3
"""Read this app's own answer key, and pick the marked option off the screen.

The question bank is Dart source (lib/core/questions.dart and its two siblings),
so it is parsed here rather than hand-copied. Two uses:

  answer_key.py --build KEY.tsv     write question -> correct choice text
  answer_key.py --pick ui.xml KEY.tsv
                                    print "x y" of the correct option on the
                                    screen the dump came from, or nothing

Reading the key is not writing state. The walk taps the option the app itself
marks correct, which is what a learner who studied does; nothing is put into the
app's storage, so the score on the result frame is the app's own count of taps
that really happened.
"""
import json
import re
import sys

SOURCES = ["lib/core/questions.dart", "lib/core/more_questions.dart",
           "lib/core/extra_questions.dart"]

ENTRY = re.compile(
    r"\n\s*Q\(\s*'([^']*)'\s*,\s*'((?:[^'\\]|\\.)*)'\s*,\s*\[(.*?)\]\s*,\s*(\d+)\s*,",
    re.S)
CHOICE = re.compile(r"'((?:[^'\\]|\\.)*)'")


def unescape(s):
    return s.replace("\\'", "'").replace('\\$', '$').replace('\\\\', '\\')


def norm(s):
    # uiautomator writes a newline inside a label as the entity "&#10;". Left in
    # place it normalises to the number 10, so "A\n$13.50" becomes "a 10 13 50"
    # and never matches the key's "$13.50".
    s = (s or "").replace("&#10;", " ").replace("&amp;", "&")
    return re.sub(r"[^a-z0-9]+", " ", s.lower()).strip()


def build(path):
    rows = 0
    with open(path, "w", encoding="utf-8") as out:
        for src in SOURCES:
            text = open(src, encoding="utf-8").read()
            for m in ENTRY.finditer(text):
                q = unescape(m.group(2))
                choices = [unescape(c) for c in CHOICE.findall(m.group(3))]
                idx = int(m.group(4))
                if not (0 <= idx < len(choices)):
                    continue
                out.write(f"{norm(q)}\t{choices[idx]}\n")
                rows += 1
    print(f"  answer key: {rows} questions", file=sys.stderr)


def nodes(xml):
    out = []
    for n in re.findall(r"<node [^>]*>", xml):
        t = re.search(r'\stext="([^"]*)"', n)
        d = re.search(r'\scontent-desc="([^"]*)"', n)
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        if not b:
            continue
        label = ((t.group(1) if t else "") + " " + (d.group(1) if d else "")).strip()
        out.append((label, *map(int, b.groups())))
    return out


def pick(xml_path, key_path):
    key = {}
    for line in open(key_path, encoding="utf-8"):
        q, _, a = line.rstrip("\n").partition("\t")
        if q:
            key[q] = a
    ns = nodes(open(xml_path, encoding="utf-8", errors="replace").read())
    # The stem is the longest label above the answer plates.
    # The answer plate's own label is "A&#10;<text>"; a question can begin with
    # "A recruit buys...", which also matches a bare letter-and-boundary test and
    # then becomes the topmost "plate", hiding the real stem. Run 51481074929's
    # dump has exactly that, so the letter has to be followed by the app's own
    # newline separator.
    plates = [n for n in ns if re.match(r"^[A-D]&#10;", n[0])]
    if not plates:
        plates = [n for n in ns if re.fullmatch(r"[A-D]", n[0].strip())]
    if not plates:
        return ""
    # The stem is not always one node sitting wholly above the first plate: it
    # can be clipped, wrapped, or split, and a rule that demands a clean box
    # above the plates falls through to a guess on those questions - which is how
    # a mock answered from the key still came out at 12 of 25. So every label
    # that is not an answer plate is a candidate, longest first, exact match
    # before prefix match.
    cands = [n for n in ns
             if len(n[0]) > 15 and not re.match(r"^[A-D]&#10;", n[0])
             and not re.fullmatch(r"[A-D]", n[0].strip())]
    cands.sort(key=lambda n: -len(n[0]))
    target = None
    for n in cands:
        hit = key.get(norm(n[0]))
        if hit is not None:
            target = hit
            break
    if target is None:
        for n in cands:
            stem = norm(n[0])
            if len(stem) < 25:
                continue
            for k, v in key.items():
                if k.startswith(stem[:35]) or stem.startswith(k[:35]):
                    target = v
                    break
            if target is not None:
                print(f"  key: clipped stem matched on a prefix ({stem[:40]!r})",
                      file=sys.stderr)
                break
    if target is None:
        # The arithmetic word problems are built at runtime, so they are not in
        # the parsed bank: _numChoices in lib/core/more_questions.dart builds
        # four options as [answer, answer+step, answer-step, answer+2*step] and
        # the question carries answer index 0. Sorted, that is
        # [answer-step, answer, answer+step, answer+2*step] - the correct value
        # is the second smallest of the four. That is the app's own construction,
        # not a guess: checked on the two frames in hand, a 175-mile trip at one
        # gallon per 25 miles (options 9, 7, 5, 11 -> 7) and 6 notebooks at $7
        # (35, 49, 42, 56 -> 42).
        nums = []
        for label, x1, y1, x2, y2 in plates:
            m = re.search(r"(-?\d+(?:\.\d+)?)", label.replace("&#10;", " "))
            if not m:
                nums = []
                break
            nums.append((float(m.group(1)), label, x1, y1, x2, y2))
        if len(nums) == 4:
            nums.sort(key=lambda n: n[0])
            pick2 = nums[1]
            print(f"  key: generated question, second-smallest value "
                  f"{pick2[0]:g} of {[n[0] for n in nums]}", file=sys.stderr)
            return f"{(pick2[2] + pick2[4]) // 2} {(pick2[3] + pick2[5]) // 2}"
        print(f"  key: no bank row for this stem ({stem[:60]!r})", file=sys.stderr)
        return ""
    want = norm(target)
    best = None
    for label, x1, y1, x2, y2 in ns:
        nl = norm(label)
        if not nl or re.fullmatch(r"[a-d]", nl):
            continue
        # The option label is "A\n$13.50", which flattens to "a 13 50", so the
        # letter comes off before the text is compared with the key.
        body = nl.split(" ", 1)[1] if len(nl) > 2 and nl[0] in "abcd" and nl[1] == " " else nl
        if (body == want
                or (len(want) > 6 and (body.startswith(want[:30]) or want.startswith(body[:30])))):
            if best is None or len(body) > len(best[0]):
                best = (body, x1, y1, x2, y2)
    if best is None:
        print(f"  key: matched the question but not its option ({want[:40]!r})",
              file=sys.stderr)
        return ""
    return f"{(best[1] + best[3]) // 2} {(best[2] + best[4]) // 2}"


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "--build":
        build(sys.argv[2])
    elif len(sys.argv) >= 4 and sys.argv[1] == "--pick":
        print(pick(sys.argv[2], sys.argv[3]))
    else:
        print(__doc__)
        sys.exit(2)
