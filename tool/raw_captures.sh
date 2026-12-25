#!/usr/bin/env bash
set -uo pipefail
PKG=com.roidnet.asvabprep; OUT="raw-captures/$1"; mkdir -p "$OUT"
APK=build/app/outputs/flutter-apk/app-release.apk
SIZE=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); W=${SIZE%x*}; H=${SIZE#*x}; echo "size $SIZE"
shot(){ adb exec-out screencap -p > "$OUT/$1.png"; echo "shot $1"; }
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
); if [ -n "$xy" ]; then echo "tap $1 $xy"; adb shell input tap $xy; sleep 4; else echo "MISS $1"; fi; }
rel(){ adb shell input tap $(($1*W/100)) $(($2*H/100)); sleep 4; }
swipe_up(){ adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*35/100)) 400; sleep 2; }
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
tap_text "Settings"; shot en_07_settings
tap_text "العربية"; sleep 3; shot ar_07_settings
tap_text "المهمة";
swipe_up; shot ar_03_route
tap_text "افتح المحطة"; shot ar_04_briefing
swipe_up; tap_text "recruit"; shot ar_05_question
tap_text "13.50"; shot ar_06_explanation
ls -la "$OUT"; md5sum "$OUT"/*.png
