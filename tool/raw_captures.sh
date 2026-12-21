#!/usr/bin/env bash
set -uo pipefail
PKG=com.roidnet.asvabprep; OUT="raw-captures/$1"; mkdir -p "$OUT"
APK=build/app/outputs/flutter-apk/app-release.apk
W=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f1); H=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f2)
echo "size ${W}x${H}"
shot(){ tap_text "Wait" >/dev/null 2>&1; adb exec-out screencap -p > "$OUT/$1.png"; echo "shot $1"; }
dump(){ adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1; }
tap_text(){ dump; xy=$(python3 - "$1" "$OUT/ui.xml" <<'PY'
import re,sys
n=sys.argv[1].lower(); xml=open(sys.argv[2],encoding='utf8',errors='replace').read()
for node in re.findall(r'<node[^>]*>',xml):
 label=' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"',node)).lower()
 b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',node)
 if b and n in label: print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2);break
PY
); if [ -n "$xy" ]; then echo "tap $1 $xy"; adb shell input tap $xy; sleep 3; else echo "MISS $1"; fi; }
rel(){ adb shell input tap $(($1*W/100)) $(($2*H/100)); sleep 3; }
swipe_up(){ adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*35/100)) 400; sleep 2; }
adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put secure accessibility_enabled 1 || true
adb shell cmd connectivity airplane-mode enable || adb shell settings put global airplane_mode_on 1
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || exit 1
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 10
# EN
shot en_01_onboarding
tap_text "Next"; shot en_02_onboarding2
tap_text "Next"; shot en_03_onboarding3
tap_text "Start"; sleep 4; rel 6 7; rel 6 7; sleep 2
shot en_04_home
swipe_up; shot en_05_route
tap_text "Open station"; shot en_06_briefing
swipe_up; tap_text "recruit"; shot en_07_question
tap_text "13.50"; shot en_08_explanation
adb shell input keyevent KEYCODE_BACK; sleep 2; adb shell input keyevent KEYCODE_BACK; sleep 2
tap_text "Settings"; shot en_09_settings
tap_text "العربية"; sleep 3; shot ar_09_settings
tap_text "المهمة"; sleep 2; shot ar_04_home
swipe_up; shot ar_05_route
tap_text "افتح المحطة"; shot ar_06_briefing
swipe_up; tap_text "recruit"; shot ar_07_question
tap_text "13.50"; shot ar_08_explanation
ls -la "$OUT"
