#!/usr/bin/env python3
"""Compose the Play phone screenshots from captures of the running app.

The eight frames in fastlane/metadata/android/*/images/phoneScreenshots/ were
made by hand: a capture of one screen placed on a designed template with a
caption. Nothing in the repo could re-draw them, so when the app changed the
art could not follow. This script is that missing step.

The template is measured from the committed art, not invented:

  canvas      1080 x 1920, background #0C1B2E
  chevrons    three stacked, gold #C19A3D, spanning y 84..168, centred
  caption     white, bold, centred, two lines, cap height 60px,
              line 1 top y 202, line 2 top y 280, block max width 668px
  device      rectangle (192,362)-(888,1886), 8px gold border, no rounding
  screen      (200,370)-(880,1878), 680 x 1508, the capture pasted 1:1

Usage:
  self-test   read a committed frame, take the screen back out of it, compose
              it again and report the difference. Proves the geometry without
              needing a capture or a device.
  compose     read captures from a directory and write frames. Refuses to
              overwrite committed art unless --apply is given, and always
              reports the per-frame difference against the committed file
              first, so a composer that cannot reproduce the art is a finding
              rather than a quiet replacement.
"""
import argparse
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

CANVAS = (1080, 1920)
BG = (12, 27, 46)
GOLD = (193, 154, 61)
WHITE = (255, 255, 255)
DEVICE = (192, 362, 888, 1886)
BORDER = 8
SCREEN = (DEVICE[0] + BORDER, DEVICE[1] + BORDER, DEVICE[2] - BORDER, DEVICE[3] - BORDER)
CAPTION_TOP = 202
CAPTION_LINE_STEP = 78
CAPTION_MAX_W = 668
CHEVRON_YS = [(84, 100), (118, 134), (152, 168)]


def draw_chevrons(draw):
    """Three stacked chevrons, centred, gold - the app's rank motif."""
    cx = CANVAS[0] // 2
    half = 120
    thickness = 16
    for (y0, y1) in CHEVRON_YS:
        draw.polygon(
            [(cx - half, y0), (cx, y0 + 34), (cx + half, y0),
             (cx + half, y0 + thickness), (cx, y0 + 34 + thickness), (cx - half, y0 + thickness)],
            fill=GOLD,
        )


CAPTION_INK_H = 60  # measured: line 1 ink height in the committed art


def fit_font(path, text, target_h=CAPTION_INK_H, start=120, min_size=40):
    """Smallest size whose ink height reaches target_h, by binary search.

    Height, not width: the committed line 1 is 668px wide and 60px tall, and
    the same size draws line 2 (no descender) at 45px - so the size is set by
    the ink height and the width follows.
    """
    lo, hi = min_size, start
    best = ImageFont.truetype(path, min_size)
    while lo <= hi:
        mid = (lo + hi) // 2
        font = ImageFont.truetype(path, mid)
        b = font.getbbox(text)
        if (b[3] - b[1]) >= target_h:
            best = font
            hi = mid - 1
        else:
            lo = mid + 1
    return best


def draw_width(font, text):
    box = font.getbbox(text)
    return box[2] - box[0]


def compose(screen_img, caption_lines, font_path):
    out = Image.new("RGB", CANVAS, BG)
    draw = ImageDraw.Draw(out)
    draw_chevrons(draw)
    y = CAPTION_TOP
    # one size for the whole caption, fitted on the longest line: the committed
    # art sets both lines at the same size (line 2 has no descender, which is
    # why its ink is 45px against line 1's 60px)
    size_font = fit_font(font_path, max(caption_lines, key=len))
    for line in caption_lines:
        font = size_font
        x0, y0, x1, y1 = font.getbbox(line)
        w = x1 - x0
        # place the ink, not the em box: the committed art has line 1 ink at y 202
        draw.text(((CANVAS[0] - w) // 2 - x0, y - y0), line, font=font, fill=WHITE)
        y += CAPTION_LINE_STEP
    screen = screen_img.resize((SCREEN[2] - SCREEN[0], SCREEN[3] - SCREEN[1]), Image.LANCZOS)
    out.paste(screen, (SCREEN[0], SCREEN[1]))
    draw.rectangle([DEVICE[0], DEVICE[1], DEVICE[2] - 1, DEVICE[3] - 1], outline=GOLD, width=BORDER)
    return out


def diff(a, b, box=None):
    import numpy as np
    aa = np.asarray(a).astype(int)
    bb = np.asarray(b).astype(int)
    if box:
        aa = aa[box[1]:box[3], box[0]:box[2]]
        bb = bb[box[1]:box[3], box[0]:box[2]]
    d = abs(aa - bb).max(axis=2)
    return {"max": int(d.max()), "pct_over_10": round(float((d > 10).mean()) * 100, 2)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["self-test", "compose"])
    ap.add_argument("--frame", default="01", help="committed frame to self-test against")
    ap.add_argument("--art", default="fastlane/metadata/android/en-US/images/phoneScreenshots")
    ap.add_argument("--captures", default="build/store_shots")
    ap.add_argument("--captions", default="tool/store_captions.json")
    ap.add_argument("--font", default="assets/fonts/Almarai-Bold.ttf")
    ap.add_argument("--apply", action="store_true", help="write frames into the art directory")
    args = ap.parse_args()

    if args.mode == "self-test":
        src = Image.open(os.path.join(args.art, f"{args.frame}.png")).convert("RGB")
        screen = src.crop(SCREEN)
        caption = ["Your mission: pass the", "ASVAB"]
        out = compose(screen, caption, args.font)
        out.save("/tmp/composer-self-test.png")
        print(json.dumps({
            "screen_region": diff(src, out, SCREEN),
            "whole_frame": diff(src, out),
            "caption_block": diff(src, out, (150, 180, 930, 340)),
        }, indent=2))
        return 0

    caps = json.load(open(args.captions))
    results = []
    for name, spec in caps.items():
        cap_path = os.path.join(args.captures, spec["capture"])
        if not os.path.exists(cap_path):
            results.append({"frame": name, "error": f"missing capture {cap_path}"})
            continue
        screen = Image.open(cap_path).convert("RGB")
        out = compose(screen, spec["caption"], args.font)
        target = os.path.join(args.art, f"{name}.png")
        entry = {"frame": name, "capture": spec["capture"]}
        if os.path.exists(target):
            entry["vs_committed"] = diff(Image.open(target).convert("RGB"), out)
        if args.apply:
            out.save(target)
            entry["written"] = target
        results.append(entry)
    print(json.dumps(results, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
