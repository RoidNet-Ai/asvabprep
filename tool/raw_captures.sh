#!/usr/bin/env bash
set -uo pipefail
PKG=com.roidnet.asvabprep; OUT="raw-captures/$1"; mkdir -p "$OUT"
APK=build/app/outputs/flutter-apk/app-release.apk
SIZE=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); W=${SIZE%x*}; H=${SIZE#*x}; echo "size $SIZE"
# Every frame must be a different picture from the one before it.
#
# On 25 December this walk produced en_09_settings.png byte-identical to en_04_home.png
# (and the Arabic pair the same way): the Settings tab was invisible to the dump, tap_text
# printed MISS and carried on, and the "settings" frame was a photograph of home. A frame
# that is the previous frame is a tap that landed nowhere, so it is an error here.
PREV_HASH=""
shot(){
  adb exec-out screencap -p > "$OUT/$1.png"
  local h; h=$(sha256sum "$OUT/$1.png" | cut -d" " -f1)
  if [ -n "$PREV_HASH" ] && [ "$h" = "$PREV_HASH" ]; then
    echo "ERROR: $1.png is identical to the previous frame - a tap landed nowhere" >&2
    exit 1
  fi
  PREV_HASH="$h"; echo "shot $1"
}
dump(){ adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1; }
tap_text(){ dump; xy=$(python3 - "$1" <<'PY'
import re,sys
n=sys.argv[1].lower()
try: xml=open('/tmp/ui.xml',encoding='utf8',errors='replace').read()
except: xml=''
best=None
for node in re.findall(r'<node[^>]*>',xml):
 label=' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"',node)).lower()
 b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',node)
 if b and n in label:
  x=(int(b.group(1))+int(b.group(3)))//2; y=(int(b.group(2))+int(b.group(4)))//2
  if best is None or y>best[1]: best=(x,y)
if best: print(*best)
PY
); if [ -n "$xy" ]; then echo "tap $1 $xy"; adb shell input tap $xy; sleep 4; else echo "ERROR: tap_text MISS: $1 - nothing on screen matched, and a walk that continues past a miss photographs the screen it did not leave" >&2; exit 1; fi; }
rel(){ adb shell input tap $(($1*W/100)) $(($2*H/100)); sleep 4; }
swipe_up(){ adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*35/100)) 400; sleep 2; }
# The bottom tab bar is in the band uiautomator cannot see.
#
# The dump's window ends at the navigation bar's top edge, about 48 dp above the bottom of
# the screen, and an immersive app paints its tab bar underneath that. Scrolling cannot
# bring a pinned bar into view, so the tap is computed from the view the device reports:
# the bar is centred about 40 dp up from the bottom edge, which in pixels is
# 40 * density / 160. Read at run time from `wm density`, never assumed.
DENS=$(adb shell wm density | grep -oE '[0-9]+' | tail -1); DENS=${DENS:-420}
TAB_Y=$(( H - (40 * DENS / 160) )); echo "density $DENS, tab bar at y=$TAB_Y of $H"
tab(){ # $1 = left|right
  local x; if [ "$1" = left ]; then x=$(( W / 6 )); else x=$(( W * 5 / 6 )); fi
  echo "tap tab $1 at $x,$TAB_Y"; adb shell input tap "$x" "$TAB_Y"; sleep 4; }
adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put secure accessibility_enabled 1 || true
adb shell cmd connectivity airplane-mode enable || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || exit 1
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 12
tap_text "Wait"
shot en_01_onboarding
tap_text "Next"; tap_text "Next"; if [ "$W" -gt "$H" ]; then rel 50 87; else rel 50 93; fi; sleep 5
rel 6 7; sleep 3; rel 6 7; sleep 3
# Home is not captured: it carries free-tier counts and a Go Pro button, and a
# frame that advertises the paywall is not store art. The navigation below stays,
# because the route shot is taken from this screen.
swipe_up; shot en_03_route
tap_text "Open station"; shot en_04_briefing
swipe_up; tap_text "recruit"; shot en_05_question
tap_text "13.50"; shot en_06_explanation
adb shell am force-stop "$PKG"; adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 8
tab right; shot en_07_settings
tap_text "العربية"; sleep 3; shot ar_07_settings
tab left;
swipe_up; shot ar_03_route
tap_text "افتح المحطة"; shot ar_04_briefing
swipe_up; tap_text "recruit"; shot ar_05_question
tap_text "13.50"; shot ar_06_explanation
ls -la "$OUT"; md5sum "$OUT"/*.png
