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

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAPTURES = os.path.join(ROOT, "test", "frames")
FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Almarai-Bold.ttf")

W, H = 1080, 1920
NAVY = (12, 27, 46)
CHEVRON = (22, 40, 62)
GOLD = (193, 154, 61)
CREAM = (244, 241, 230)
BEZEL = (8, 18, 32)

# (capture, headline, locale). The copy is what the app does, in the app's words.
FRAMES = [
    ("en_home", "Your mission: pass\nthe ASVAB", "en-US"),
    ("en_other0", "9 stations. One\nclear route.", "en-US"),
    ("en_question", "Tap a station,\nsee its questions", "en-US"),
    ("en_question2", "Tap a free question\nto open it", "en-US"),
    ("en_answer", "Every answer\nexplained, free", "en-US"),
    ("en_other1", "Your route to\nenlistment", "en-US"),
    ("en_question3", "1104 questions\nacross 9 sections", "en-US"),
]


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


def wrap(draw, text, font, max_w):
    lines = []
    for para in text.split("\n"):
        words, cur = para.split(), ""
        for w in words:
            t = (cur + " " + w).strip()
            if draw.textlength(t, font=font) <= max_w or not cur:
                cur = t
            else:
                lines.append(cur)
                cur = w
        if cur:
            lines.append(cur)
    return lines


def frame(capture, headline, out_path):
    im = background()
    d = ImageDraw.Draw(im)
    mark(d)
    f = ImageFont.truetype(FONT_BOLD, 88)
    lines = wrap(d, headline, f, W - 140)
    y = 200
    for ln in lines:
        w = d.textlength(ln, font=f)
        d.text(((W - w) / 2, y), ln, font=f, fill=CREAM)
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
    im.save(out_path, optimize=True)


def main():
    made = {}
    for i, (capture, headline, locale) in enumerate(FRAMES, 1):
        out_dir = os.path.join(ROOT, "fastlane", "metadata", "android", locale, "images", "phoneScreenshots")
        os.makedirs(out_dir, exist_ok=True)
        out = os.path.join(out_dir, "%02d.png" % i)
        frame(capture, headline, out)
        made[locale] = made.get(locale, 0) + 1
    for locale, n in made.items():
        print("store frames: %s %d" % (locale, n))


if __name__ == "__main__":
    main()
