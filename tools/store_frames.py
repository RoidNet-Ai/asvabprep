#!/usr/bin/env python3
"""Draw the Play phone frames from this repo's own captures.

Input: test/frames/<lang>_*.png, written by test/store_frames_test.dart with
STORE_FRAMES=1. Output: fastlane/metadata/android/<locale>/images/phoneScreenshots/NN.png.

Every number in the copy is the app's own: 1104 questions across 9 sections, and
a free tier of 383 (35% of each section, capped at 100). Those are the numbers the
app displays and the numbers its own tests assert (bank_test.dart and
bank_quality_test.dart both require bank.length >= 1100). The frames that used to
carry "165 free questions" and "486 questions in all" were stale by a whole bank
generation, and that number is gone.

Run: python3 tools/store_frames.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from PIL import Image, ImageDraw, ImageFont

from frames_table import CAPTURES, FRAMES, ROOT  # noqa: E402

FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Almarai-Bold.ttf")

W, H = 1080, 1920
NAVY = (12, 27, 46)
CHEVRON = (22, 40, 62)
GOLD = (193, 154, 61)
CREAM = (244, 241, 230)
BEZEL = (8, 18, 32)

# (capture, headline, locale, lang). The copy is what the app does, in the app's
# words. No frame states that anything is free: the copy gate refuses that word in
# art, and its own docstring records why - Apple rejected pinkwallpaper under 2.3.7
# for screenshots that said "Free". The free tier is described in the listing, where
# a number can be checked against the app.
#
# The Arabic follows the register the fleet's other Arabic sets use
# (budgetplanner): short, two lines, second person, no exclamation marks - not a
# word-for-word translation of the English.
#
# Every entry names a capture the harness actually writes, and every capture appears
# once. The previous table named ar_home and ar_question twice each, so two of the
# five Arabic panels were the same picture under two captions - the defect RULES.md
# section 6 calls a caption with a lie on it. It also captioned question screens as
# if they were the station page ("Tap a station, see its questions" over a question).
# A caption now says what its own picture shows; check_set_files.py refuses a table
# that names a capture twice or a panel the table does not produce.


def background():
    im = Image.new("RGB", (W, H), NAVY)
    d = ImageDraw.Draw(im)
    # faint chevrons, the same mark as the icon, so the ground is not flat
    for i, y in enumerate(range(-80, H + 240, 220)):
        for k in range(6):
            x = -200 + k * 300
            d.line([(x, y), (x + 150, y + 110), (x + 300, y)], fill=CHEVRON, width=26)
    return im


def mark(d):
    """Three gold chevrons, centred, at the top."""
    cx, y = W // 2, 74
    for i in range(3):
        top = y + i * 34
        d.line([(cx - 70, top), (cx, top + 40), (cx + 70, top)], fill=GOLD, width=16, joint="curve")


RTL = dict(direction="rtl", language="ar")


def draw_line(d, x, y, text, font, fill, rtl):
    d.text((x, y), text, font=font, fill=fill, **(RTL if rtl else {}))


def wrap(draw, text, font, max_w, rtl=False):
    lines = []
    for para in text.split("\n"):
        words, cur = para.split(), ""
        for w in words:
            t = (cur + " " + w).strip()
            if draw.textlength(t, font=font, **(RTL if rtl else {})) <= max_w or not cur:
                cur = t
            else:
                lines.append(cur)
                cur = w
        if cur:
            lines.append(cur)
    return lines


def frame(capture, headline, out_path, lang="en"):
    """Draw one panel. With out_path=None the image is returned and nothing is written."""
    im = background()
    d = ImageDraw.Draw(im)
    mark(d)
    rtl = lang == "ar"
    f = ImageFont.truetype(FONT_BOLD, 88)
    lines = wrap(d, headline, f, W - 140, rtl=rtl)
    y = 200
    for ln in lines:
        w = d.textlength(ln, font=f, **(RTL if rtl else {}))
        draw_line(d, (W - w) / 2, y, ln, f, CREAM, rtl)
        y += 104

    shot = Image.open(os.path.join(CAPTURES, capture + ".png")).convert("RGB")
    top = max(y + 60, 470)
    avail_h = H - top - 40
    scale = min((W - 240) / shot.width, avail_h / shot.height)
    sw, sh = int(shot.width * scale), int(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    x = (W - sw) // 2
    r = 34
    d.rounded_rectangle([x - 12, top - 12, x + sw + 12, top + sh + 12], r + 10, fill=GOLD)
    d.rounded_rectangle([x - 6, top - 6, x + sw + 6, top + sh + 6], r + 5, fill=BEZEL)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh], r, fill=255)
    im.paste(shot, (x, top), mask)
    if out_path is None:
        return im
    im.save(out_path, optimize=True)
    return im


# Two numbers, both measured on 26 Dec 2026 against the art as it shipped: mean
# absolute difference 0.029 of 255, worst cell mean 0.2. The limits are five and ten
# times those, so antialiasing and font hinting pass and anything structural fails: a
# changed screen, caption or count moves whole regions, not a tenth of a level.
MEAN_MAX = 0.15
CELL_MAX = 2.0
CELLS = (8, 6)


def _diff(a, b):
    from PIL import ImageChops
    d = ImageChops.difference(a.convert("RGB"), b.convert("RGB"))
    w, h = d.size
    px = list(d.getdata())
    mean = sum(max(p) for p in px) / len(px)
    rows, cols = CELLS
    worst = 0.0
    for r in range(rows):
        for c in range(cols):
            cell = list(d.crop((c * w // cols, r * h // rows,
                                (c + 1) * w // cols, (r + 1) * h // rows)).getdata())
            worst = max(worst, sum(max(p) for p in cell) / len(cell))
    return mean, worst


def check():
    """Render every panel and compare it with what is committed."""
    from PIL import Image as _I
    seen = {}
    bad = []
    for capture, headline, locale, lang in FRAMES:
        seen[locale] = seen.get(locale, 0) + 1
        path = os.path.join(ROOT, "fastlane", "metadata", "android", locale,
                            "images", "phoneScreenshots", "%02d.png" % seen[locale])
        if not os.path.exists(path):
            bad.append("%s %02d: no committed panel" % (locale, seen[locale]))
            continue
        drawn = frame(capture, headline, None, lang)
        mean, worst = _diff(drawn, _I.open(path))
        flag = "" if mean <= MEAN_MAX and worst <= CELL_MAX else "  <-- DRIFT"
        print("%s %02d  %s  mean %.3f  worst cell %.2f%s"
              % (locale, seen[locale], capture, mean, worst, flag))
        if mean > MEAN_MAX or worst > CELL_MAX:
            bad.append("%s %02d: mean %.3f, worst cell %.2f" % (locale, seen[locale], mean, worst))
    if bad:
        print("check: the art and the captures disagree")
        for b in bad:
            print("  -", b)
        return 1
    print("check: every panel matches what the compositor draws today")
    return 0


def main():
    made = {}
    seen = {}
    for capture, headline, locale, lang in FRAMES:
        seen[locale] = seen.get(locale, 0) + 1
        out_dir = os.path.join(ROOT, "fastlane", "metadata", "android", locale, "images", "phoneScreenshots")
        os.makedirs(out_dir, exist_ok=True)
        out = os.path.join(out_dir, "%02d.png" % seen[locale])
        frame(capture, headline, out, lang)
        made[locale] = seen[locale]
    for locale, n in made.items():
        print("store frames: %s %d" % (locale, n))


if __name__ == "__main__":
    import sys
    if "--check" in sys.argv:
        sys.exit(check())
    main()
