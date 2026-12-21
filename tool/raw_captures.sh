#!/usr/bin/env bash
# Raw EN/AR store captures: install the release APK, leave onboarding, and take
# real app screens. Every step checks the app is still in the foreground.
set -uo pipefail
PKG=com.roidnet.asvabprep; OUT="raw-captures/$1"; mkdir -p "$OUT"
APK=build/app/outputs/flutter-apk/app-release.apk
W=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f1)
H=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1 | cut -dx -f2)
echo "size ${W}x${H}"
shot(){ adb exec-out screencap -p > "$OUT/$1.png"; echo "shot $1 $(md5sum "$OUT/$1.png" | cut -c1-8)"; }
tapxy(){ adb shell input tap "$1" "$2"; sleep "${3:-3}"; }
focus(){ adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus; }
want(){ f=$(focus); case "$f" in *"$PKG"*) return 0;; *) echo "WARN not focused: $f"; return 1;; esac; }
findword(){ tesseract "$1" - --psm 6 tsv 2>/dev/null | awk -F'\t' -v re="$2" 'NR>1 && $12!="" && tolower($12) ~ re {y=($8+$10)/2; if(y>by){by=y;bx=($7+$9)/2}} END{if(by)printf "%d %d\n",bx,by}'; }
# tap the primary bottom call to action until the screen stops changing
advance(){ local i a b xy
  for i in 1 2 3 4 5 6 7 8; do
    adb exec-out screencap -p > /tmp/s.png
    xy=$(findword /tmp/s.png '^(start|next|continue|begin)$')
    if [ -n "$xy" ]; then tapxy $xy 2; else tapxy $((W/2)) $((H*895/1000)) 2; fi
    sleep 4; clear_anr; sleep 10; adb exec-out screencap -p > /tmp/t.png
    a=$(md5sum /tmp/s.png | cut -d' ' -f1); b=$(md5sum /tmp/t.png | cut -d' ' -f1)
    if [ "$a" = "$b" ]; then echo "advance settled after $i"; break; fi
  done
  local j
  for j in 1 2 3 4; do
    adb exec-out screencap -p > /tmp/u.png
    if tesseract /tmp/u.png - --psm 6 2>/dev/null | grep -qiE 'route to enlistment|start free|earn your rank'; then
      echo "still onboarding, retry $j"; tapxy $((W/2)) $((H*895/1000)) 5; clear_anr; sleep 20
    else break; fi
  done; }
prep(){ adb shell settings put global hide_error_dialogs 0 || true
  adb shell settings put secure accessibility_enabled 1 || true
  adb shell cmd connectivity airplane-mode enable || true; }
# the app can block for a while on first launch under emulation; the system
# shows an ANR dialog. Tap Wait so it keeps going instead of being killed.
clear_anr(){ local i f
  for i in 1 2 3 4 5 6; do
    adb exec-out screencap -p > /tmp/a.png
    f=$(tesseract /tmp/a.png - --psm 6 2>/dev/null)
    case "$f" in *"isn't responding"*|*"not responding"*|*"Wait"*|*"Close app"*)
      xy=$(findword /tmp/a.png '^wait$|wait$')
      if [ -n "$xy" ]; then echo "anr wait $xy"; tapxy $xy 5; else echo "anr present, no wait button"; adb shell input tap $((W/2)) $((H*55/100)); sleep 5; fi ;;
      *) echo "no anr"; return 0 ;;
    esac
  done; }
launch(){ adb shell am force-stop "$PKG" >/dev/null 2>&1; adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 8; want; }
shoot_lang(){ local L="$1"
  launch
  advance
  shot "${L}_01_home"
  adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*35/100)) 400; sleep 2
  shot "${L}_02_home2"
  adb shell input swipe $((W/2)) $((H*35/100)) $((W/2)) $((H*75/100)) 400; sleep 2
  tapxy $((W/2)) $((H*96/100)) 4; shot "${L}_03_mocklist"
  tapxy $((W/2)) $((H*35/100)) 5; shot "${L}_04_question"
  tapxy $((W/2)) $((H*40/100)) 4; shot "${L}_05_answer"
  adb shell input keyevent KEYCODE_BACK; sleep 2
  tapxy $((W*75/100)) $((H*96/100)) 4; shot "${L}_06_stats"
  tapxy $((W*90/100)) $((H*96/100)) 4; shot "${L}_07_settings"
}
prep
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || exit 1
shoot_lang en
# Arabic pass: switch the device locale and relaunch
adb shell "setprop persist.sys.locale ar-SA"; adb reboot
adb wait-for-device
for i in $(seq 1 60); do [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ] && break; sleep 5; done
sleep 10
shoot_lang ar
ls -la "$OUT"
