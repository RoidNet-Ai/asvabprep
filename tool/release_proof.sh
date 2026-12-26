#!/usr/bin/env bash
# Release-build proof on an emulator with the exact APK that ships to the
# owner: clean install, onboarding, first paywall, discount on close,
# home with free/locked counts, a free question with explanation,
# settings, launcher icon, and a FATAL/ANR check. Ads: until the owner
# creates the asvabprep AdMob record the ids are empty and AdsInit must
# log "unconfigured" (ad-free, no crash, no empty banner box); once ids
# land, the same script records the ready state.
set -uo pipefail
PKG=com.roidnet.asvabprep
OUT=release-shots
mkdir -p "$OUT"
FAIL=0
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"

shot() { local f="$OUT/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
dump_ui() {
  adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
  [ -s "$OUT/ui.xml" ]
}
tap_text() {
  local needle="$1" xy
  dump_ui
  xy=$(python3 - "$needle" <<'PY'
import re,sys
needle=sys.argv[1].lower()
xml=open('release-shots/ui.xml',encoding='utf8',errors='replace').read()
for node in re.findall(r'<node[^>]*>',xml):
    label=' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"',node)).lower()
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',node)
    if b and needle in label:
        print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2); break
PY
)
  if [ -z "$xy" ]; then echo "::error::tap_text MISS: $needle"; FAIL=1; return 1; fi
  echo "tap '$needle' at $xy"; adb shell input tap $xy; sleep 3; return 0
}
see_text() {
  dump_ui
  if grep -qi "$1" "$OUT/ui.xml"; then echo "OK: sees '$1'"; else echo "::error::missing on screen: $1"; FAIL=1; fi
}

adb shell settings put global hide_error_dialogs 1 || true
# Flutter exposes its semantics tree to uiautomator only when
# accessibility is on; without it button labels are invisible to taps.
adb shell settings put secure accessibility_enabled 1 || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c || true
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 10
shot 01_onboarding
see_text "Your route to enlistment"
adb shell input tap 995 195; sleep 3
sleep 4
shot 02_paywall
see_text "Unlock the full mission"
adb shell input tap 70 160; sleep 3
sleep 3
shot 03_discount
see_text "special offer"
adb shell input tap 70 160; sleep 3
sleep 3
shot 04_home
see_text "MISSION: ENLISTMENT"
see_text "free"
adb shell input swipe 540 1800 540 700 400; sleep 2
shot 05_route
see_text "locked"
# Tap the first station plate itself (not only its button).
tap_text "Open station"
sleep 3
shot 06_briefing
see_text "Station briefing"
see_text "Tap a free question"
adb shell input swipe 540 1800 540 900 400; sleep 2
# Tap a free question row: it must open that question (owner bug check).
tap_text "recruit"
sleep 3
shot 07_question
see_text "Question 1 of"
# Answer it and check the explanation briefing appears.
tap_text "13.50"
sleep 3
shot 08_explanation
see_text "Correct"
adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell input keyevent KEYCODE_BACK; sleep 3
adb shell input swipe 540 700 540 1800 400; sleep 2
adb shell input tap 810 2260; sleep 3
sleep 3
shot 09_settings
see_text "Language"
# Background/foreground cycle (app-open gate) must not crash.
adb shell input keyevent KEYCODE_HOME; sleep 3
shot 10_launcher
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 5
shot 11_resumed
echo "--- AdsInit/Billing log lines ---"
adb logcat -d 2>/dev/null | grep -E 'AdsInit|Billing' | tail -20 || true
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in com.roidnet.asvabprep' >/dev/null; then
  echo "::error::FATAL or ANR in logcat"; FAIL=1
else
  echo "OK: no FATAL/ANR"
fi
exit $FAIL
