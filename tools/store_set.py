#!/usr/bin/env python3
"""Draw the Play phone and Apple 6.9-inch sets from this repo's own captures.

This is the composer this repo already ships (tools/store_frames.py), extended
to the three languages the listings carry and to the two canvases the two
stores want. It draws the app's own identity - navy ground, gold chevrons, the
cut-corner card - and pastes the app's own capture inside the card. Nothing is
invented and nothing is stretched: the capture is scaled to the card's width and
cropped to the card's height, so what a frame shows is what the app drew.

Input:  test/frames/<pass>_<locale>_NN_<screen>.png, written by
        test/store_capture_test.dart at play 1170x2080 and apple 1170x2900.
Output: fastlane/metadata/android/<locale>/images/phoneScreenshots/NN.png   1080x1920
        fastlane/metadata/android/<locale>/images/featureGraphic.png       1024x500
        fastlane/screenshots/<ios-locale>/designed/NN.png                  1290x2796

Play accepts a screenshot whose longer side is at most twice the shorter, so the
Play canvas is 1080x1920 (1.78:1). The 1290x2796 canvas is Apple's large-display
size, which Apple scales down for the medium display.

Every number in the copy is the app's own: 1,104 questions across 9 sections
(README, bank_test.dart requires >= 1100) and a 25-question timed field test
(AppConfig.mockQuestionCount). No frame says "free", carries a price, or shows
a paywall - the screens with free-tier counts and the Go Pro button are not in
the frame list at all, by name.
"""
import os, sys

from collections import Counter
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAPTURES = os.path.join(ROOT, "test", "frames")
FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "Almarai-Bold.ttf")
FONT_REGULAR = os.path.join(ROOT, "assets", "fonts", "Almarai-Regular.ttf")

NAVY = (12, 27, 46)
CHEVRON = (22, 40, 62)
GOLD = (193, 154, 61)
CREAM = (244, 241, 230)
BEZEL = (8, 18, 32)
OLIVE = (74, 87, 51)

# locale -> (Play folder, Apple folder)
LOCALES = {
    "en": ("en-US", "en-US"),
    "ar": ("ar", "ar"),
    "es": ("es-419", "es-ES"),
}

# (screen, headline, subline) per language. Ten frames; the Play set takes the
# first eight. Each screen is a different capture, so no two frames show the
# same screen, and the kinds are mixed: onboarding, question, answered,
# explanation, wrong answer, timed test.
SET = {
    "en": [
        ("01_onboarding1", "Your route\nto enlistment", "9 stations. One route."),
        ("06_question1", "Practice the way\nthe test asks", "A, B, C, D - no trick formats"),
        ("07_answer1", "Every answer\nexplained", "A short reason, not just a letter"),
        ("08_question2", "1,104 original\nquestions", "Written for this app, with reasons"),
        ("12_question4", "9 of the 10\nCAT subtests", "Words, reading, science and trades"),
        ("15_answerWrong", "Learn from\nthe miss", "Every wrong pick is explained too"),
        ("21_mock1", "Timed field\ntest: 25", "A countdown, like the real thing"),
        ("10_question3", "Arithmetic, math\nand shop", "Every section on its own route"),
        ("14_question5", "Science and\nmechanics", "General science to electronics"),
        ("03_onboarding3", "Built for the\nASVAB", "One exam, one clear route"),
    ],
    "ar": [
        ("01_onboarding1", "طريقك إلى\nالتجنيد", "9 محطات. طريق واحد."),
        ("06_question1", "تدرّب كما\nيسأل الاختبار", "أ ب ج د، بلا صيغ ملتوية"),
        ("07_answer1", "كل إجابة\nمشروحة", "سبب قصير، لا حرف فقط"),
        ("08_question2", "1104 سؤالًا\nأصلية", "مكتوبة لهذا التطبيق مع الأسباب"),
        ("12_question4", "9 من 10\nاختبارات فرعية", "كلمات وقراءة وعلوم ومهن"),
        ("15_answerWrong", "تعلّم من\nالخطأ", "كل اختيار خاطئ مشروح أيضًا"),
        ("21_mock1", "اختبار ميداني\nبوقت: 25", "عدّاد تنازلي كما في الاختبار"),
        ("10_question3", "حساب ورياضيات\nوورشة", "كل قسم على مساره"),
        ("14_question5", "علوم\nوميكانيكا", "من العلوم العامة إلى الإلكترونيات"),
        ("03_onboarding3", "مصمّم\nلاختبار ASVAB", "اختبار واحد، طريق واضح"),
    ],
    "es": [
        ("01_onboarding1", "Tu ruta al\nalistamiento", "9 estaciones. Una ruta."),
        ("06_question1", "Practica como\npregunta el examen", "A, B, C, D: sin formatos raros"),
        ("07_answer1", "Cada respuesta\nexplicada", "Una razón corta, no solo la letra"),
        ("08_question2", "1.104 preguntas\noriginales", "Escritas para esta app, con razones"),
        ("12_question4", "9 de las 10\nsubpruebas", "Palabras, lectura, ciencia y oficios"),
        ("15_answerWrong", "Aprende del\nerror", "Cada fallo también se explica"),
        ("21_mock1", "Prueba de campo\ncronometrada: 25", "Con cuenta atrás, como el examen"),
        ("10_question3", "Aritmética,\nmatemáticas y taller", "Cada sección en su ruta"),
        ("14_question5", "Ciencia y\nmecánica", "De ciencia general a electrónica"),
        ("03_onboarding3", "Hecho para el\nASVAB", "Un examen, una ruta clara"),
    ],
}

# A frame whose caption is about something at the bottom of the screen shows the
# whole screen: the explanation, the wrong-answer panel, the timed test. Every
# other frame fills the card with the top of the screen, cut in a paragraph gap.
MODE = {
    "01_onboarding1": "fit",
    "03_onboarding3": "fit",
    "07_answer1": "fit",
    "15_answerWrong": "fit",
    "21_mock1": "fit",
}

PLAY_FRAMES = 8
APPLE_FRAMES = 10


def background(w, h):
    im = Image.new("RGB", (w, h), NAVY)
    d = ImageDraw.Draw(im)
    step = int(h * 0.115)
    width = max(10, int(w * 0.024))
    for y in range(-step, h + step, step):
        for k in range(6):
            x = -int(w * 0.2) + k * int(w * 0.3)
            d.line([(x, y), (x + int(w * 0.14), y + int(step * 0.5)),
                    (x + int(w * 0.28), y)], fill=CHEVRON, width=width)
    return im


def mark(d, w):
    cx, y = w // 2, int(w * 0.07)
    for i in range(3):
        top = y + i * int(w * 0.032)
        half = int(w * 0.065)
        d.line([(cx - half, top), (cx, top + int(w * 0.037)), (cx + half, top)],
               fill=GOLD, width=max(6, int(w * 0.015)), joint="curve")


RTL = dict(direction="rtl", language="ar")


def draw_line(d, x, y, text, font, fill, rtl):
    d.text((x, y), text, font=font, fill=fill, **(RTL if rtl else {}))


def wrap(draw, text, font, max_w, rtl=False):
    lines = []
    for para in text.split("\n"):
        cur = ""
        for word in para.split():
            t = (cur + " " + word).strip()
            if draw.textlength(t, font=font, **(RTL if rtl else {})) <= max_w or not cur:
                cur = t
            else:
                lines.append(cur)
                cur = word
        if cur:
            lines.append(cur)
    return lines


def frame(screen, headline, sub, out_path, capture_path, w, h, lang, mode="fill"):
    im = background(w, h)
    d = ImageDraw.Draw(im)
    mark(d, w)
    rtl = lang == "ar"

    size = int(w * 0.082)
    f = ImageFont.truetype(FONT_BOLD, size)
    lines = wrap(d, headline, f, w - int(w * 0.13), rtl=rtl)
    y = int(h * 0.135)
    for ln in lines:
        lw = d.textlength(ln, font=f, **(RTL if rtl else {}))
        draw_line(d, (w - lw) / 2, y, ln, f, CREAM, rtl)
        y += int(size * 1.18)

    fs = int(w * 0.036)
    sf = ImageFont.truetype(FONT_REGULAR, fs)
    for ln in wrap(d, sub, sf, w - int(w * 0.16), rtl=rtl):
        lw = d.textlength(ln, font=sf, **(RTL if rtl else {}))
        draw_line(d, (w - lw) / 2, y + int(w * 0.02), ln, sf, GOLD, rtl)
        y += int(fs * 1.35)

    shot = Image.open(capture_path).convert("RGB")
    top = max(y + int(h * 0.035), int(h * 0.28))
    avail_h = h - top - int(h * 0.02)
    card_w = w - int(w * 0.13)
    # The capture fills the card's width and is cropped to the card's height, so
    # the screen is shown at the size the app draws it rather than shrunk whole
    # into the card. Cropping at the card's bottom edge is the frame's own edge,
    # and the capture's last rows there are the app's own surface.
    if mode == "fill":
        scale = card_w / shot.width
        sw = card_w
        sh = min(int(shot.height * scale), avail_h)
    else:
        # fit: the whole screen, scaled to the card, so nothing the caption
        # promises is below the frame's edge.
        scale = min(card_w / shot.width, avail_h / shot.height)
        sw = int(shot.width * scale)
        sh = int(shot.height * scale)
    shot = shot.resize((sw, int(shot.height * scale)), Image.LANCZOS)
    # The card's bottom edge must land on a blank row, not inside a line: a
    # sentence cut by the frame edge reads as a broken app, and a check that
    # only asks whether the pixels are real will not say a word. Walk up from
    # the card's limit to the first row that is uniform across the width, and
    # cut there. If no blank row exists in the last 320 rows the card keeps the
    # limit and the frame is named in the run output.
    cut = sh
    if mode == "fill":
        # A paragraph gap is several blank rows; the gap between two lines of
        # one paragraph is one or two. Cutting in a gap is what keeps a
        # sentence whole at the frame's edge.
        run = 0
        y = sh - 1
        while y > max(sh - 420, 40):
            row = list(shot.crop((0, y, sw, y + 1)).getdata())
            first = row[0]
            blank = all(abs(px[0] - first[0]) <= 3 and abs(px[1] - first[1]) <= 3
                        and abs(px[2] - first[2]) <= 3 for px in row)
            run = run + 1 if blank else 0
            if run >= 18:
                cut = y + 2   # just below the last inked row of the block above
                break
            y -= 1
        else:
            print("no paragraph gap under", capture_path, "- card kept its limit", sh)
    shot = shot.crop((0, 0, sw, cut))
    sh = cut
    # Every card ends on the same row. A set whose device card changes height
    # frame to frame reads as assembled rather than designed, even when each
    # frame is individually true. A frame whose content ends higher keeps the
    # app's own paper below it - the dominant colour of its own last row -
    # rather than closing the card early.
    if sh < avail_h:
        row = list(shot.crop((0, sh - 1, sw, sh)).getdata())
        paper = Counter(row).most_common(1)[0][0]
        tall = Image.new("RGB", (sw, avail_h), paper)
        tall.paste(shot, (0, 0))
        shot = tall
        sh = avail_h
    x = (w - sw) // 2
    r = int(w * 0.032)
    d.rounded_rectangle([x - int(w * 0.012), top - int(w * 0.012),
                         x + sw + int(w * 0.012), top + sh + int(w * 0.012)],
                        r + int(w * 0.01), fill=GOLD)
    d.rounded_rectangle([x - int(w * 0.006), top - int(w * 0.006),
                         x + sw + int(w * 0.006), top + sh + int(w * 0.006)],
                        r + int(w * 0.005), fill=BEZEL)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh], r, fill=255)
    im.paste(shot, (x, top), mask)
    im.save(out_path, optimize=True)
    return out_path


def feature(lang, out_path):
    w, h = 1024, 500
    im = background(w, h)
    d = ImageDraw.Draw(im)
    mark(d, w)
    rtl = lang == "ar"
    title = {"en": "ASVAB Prep\nEnlist Path 2027",
             "ar": "تحضير ASVAB\nطريق التجنيد 2027",
             "es": "ASVAB Prep\nEnlist Path 2027"}[lang]
    f = ImageFont.truetype(FONT_BOLD, 56)
    lines = title.split("\n")
    y = 178
    for ln in lines:
        lw = d.textlength(ln, font=f, **(RTL if rtl else {}))
        draw_line(d, (w - lw) / 2, y, ln, f, CREAM, rtl)
        y += 76
    sub = {"en": "1,104 questions · 9 sections · a reason for every answer",
           "ar": "1104 سؤالًا · 9 أقسام · سبب لكل إجابة",
           "es": "1.104 preguntas · 9 secciones · una razón por respuesta"}[lang]
    # The subline shrinks until it fits inside the canvas with a margin: a
    # line that touches the edge reads as a crop.
    size = 30
    while size > 16:
        sf = ImageFont.truetype(FONT_REGULAR, size)
        if d.textlength(sub, font=sf, **(RTL if rtl else {})) <= w - 120:
            break
        size -= 2
    lw = d.textlength(sub, font=sf, **(RTL if rtl else {}))
    draw_line(d, (w - lw) / 2, y + 6, sub, sf, GOLD, rtl)
    im.save(out_path, optimize=True)
    return out_path


def main():
    made = []
    for lang, (play_loc, ios_loc) in LOCALES.items():
        shots = SET[lang]
        play_dir = os.path.join(ROOT, "fastlane", "metadata", "android", play_loc,
                                "images", "phoneScreenshots")
        os.makedirs(play_dir, exist_ok=True)
        for old in os.listdir(play_dir):
            if old.endswith(".png"):
                os.remove(os.path.join(play_dir, old))
        for i, (screen, head, sub) in enumerate(shots[:PLAY_FRAMES], start=1):
            cap = os.path.join(CAPTURES, f"play_{lang}_{screen}.png")
            out = os.path.join(play_dir, f"{i:02d}.png")
            made.append(frame(screen, head, sub, out, cap, 1080, 1920, lang,
                              MODE.get(screen, "fill")))

        ios_dir = os.path.join(ROOT, "fastlane", "screenshots", ios_loc, "designed")
        os.makedirs(ios_dir, exist_ok=True)
        # Only the numbered frames are this script's to replace: the header and
        # search creatives live in the same directory and are not drawn here.
        for old in os.listdir(ios_dir):
            if old.endswith(".png") and old.split(".")[0].isdigit():
                os.remove(os.path.join(ios_dir, old))
        for i, (screen, head, sub) in enumerate(shots[:APPLE_FRAMES], start=1):
            cap = os.path.join(CAPTURES, f"apple_{lang}_{screen}.png")
            out = os.path.join(ios_dir, f"{i:02d}.png")
            made.append(frame(screen, head, sub, out, cap, 1290, 2796, lang,
                              MODE.get(screen, "fill")))

        ipad_dir = os.path.join(ROOT, "fastlane", "screenshots", ios_loc, "designed-ipad")
        os.makedirs(ipad_dir, exist_ok=True)
        for i, (screen, head, sub) in enumerate(shots[:APPLE_FRAMES], start=1):
            cap = os.path.join(CAPTURES, f"ipad_{lang}_{screen}.png")
            out = os.path.join(ipad_dir, f"{i:02d}.png")
            made.append(frame(screen, head, sub, out, cap, 2064, 2752, lang,
                              MODE.get(screen, "fill")))

        made.append(feature(lang, os.path.join(
            ROOT, "fastlane", "metadata", "android", play_loc, "images",
            "featureGraphic.png")))
    for p in made:
        print("wrote", os.path.relpath(p, ROOT))


if __name__ == "__main__":
    main()
