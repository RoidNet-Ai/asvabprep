#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
#
# Five defects this harness exists to prevent. Every one produced frames that
# looked plausible, and every one was a belief about the device that had not
# been checked:
#   1. uiautomator writes the hierarchy as ONE line. Splitting with `tr` does
#      nothing, so a label search returns the root node's bounds and every tap
#      lands at screen centre. Split with `grep -o '<node [^>]*>'` instead.
#   2. A BACK that exits the app leaves the launcher on screen. Assert the app
#      is the focused window before every capture.
#   3. A uniform frame is a launcher, a blank screen or a frozen app. Fail on
#      a standard deviation under 0.03 rather than shipping it.
#   4. With a `wm size` override, uiautomator bounds and `input tap` may use
#      different coordinate spaces. Do not assume either: tap, then check that
#      the screen changed, and try the other space if it did not.
#   5. With network and no AdMob ids the SDK serves TEST AD creatives, which
#      render inside the app. Airplane mode before the walk.
# Plus: assert on a string unique to the destination screen, never on the
# label of the thing being tapped, because that label is on screen either way.
# Store screenshot capture from the real release APK on a real emulator.
# Gates: the app must be the focused window, the screen must contain a string
# unique to that screen, and no capture may be flat. Ads are blocked by
# cutting the network, so no test-ad banner can land in a frame.
set -uo pipefail
adbq() { timeout 90 adb "$@" || echo "adb timeout: $*"; }
# With a wm size override, uiautomator reports bounds in the override space
# while `input tap` injects in the physical space. Taps must be converted, or
# every tap lands somewhere else on the screen.
phys_scale() {
  timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    END { if (ow == "") { ow=pw; oh=ph } print (pw/ow), (ph/oh) }
  '
}
PKG="${PKG:-com.roidnet.asvabprep}"
OUT=store-shots
mkdir -p "$OUT" "$OUT/rejected"
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
LANGS="${1:-en,ar,es}"
SIZES="${SIZES:-1290x2796:480}"
BAD=0


# Signature of what is on screen, ignoring the status-bar clock, so a tap can
# be checked for having changed anything at all.
ui_sig() {
  grep -o '<node [^>]*>' "$OUT/ui.xml" 2>/dev/null \
    | grep -o 'content-desc="[^"]*"' | grep -v 'content-desc=""' | md5sum | cut -d' ' -f1
}
# Confirm a screen is present without capturing it. Used for waypoints whose
# own text is banned in a frame (home shows the free counts, settings shows the
# developer name), so they can be navigated through but never shot.
check_screen() {
  local marker="$1" name="$2" m
  dump_ui
  while IFS= read -r m; do
    [ -z "$m" ] && continue
    if grep -q -F -- "$m" "$OUT/ui.xml"; then echo "ok at $name"; return 0; fi
  done < <(printf '%s\n' "$marker" | tr '|' '\n')
  echo "::error::not at $name (wanted '$marker'); screen says: $(grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | grep -v 'content-desc=""' | head -6 | tr '\n' ' ')"; cp "$OUT/ui.xml" "$OUT/rejected/NOTAT_$name.xml" 2>/dev/null; BAD=$((BAD+1)); return 1
}

# Return to the home screen: BACK until the home marker is on screen. One BACK
# is not enough when the quiz is two routes deep, and a missed return makes
# every later tab tap miss silently.
go_home() {
  local marker="$1" i=0
  while [ "$i" -lt 4 ]; do
    dump_ui
    if grep -q -F -- "$marker" "$OUT/ui.xml"; then return 0; fi
    timeout 60 adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    i=$((i + 1))
  done
  echo "::error::could not get back home (marker '$marker')"; BAD=$((BAD+1)); return 1
}

# Tap a point given in uiautomator (override) space. Whether `input tap` wants
# override or physical coordinates differs by device image, so try the
# override point first and, if nothing on screen changed, try the converted
# one. Whichever works is recorded in tap-space.log.
tap_point() {
  local ox="$1" oy="$2" label="${3:-point}" sx sy px py before after
  read -r sx sy < <(phys_scale)
  px=$(awk -v x="$ox" -v s="$sx" 'BEGIN{printf "%d", x*s}')
  py=$(awk -v y="$oy" -v s="$sy" 'BEGIN{printf "%d", y*s}')
  before=$(ui_sig)
  timeout 60 adb shell input tap "$ox" "$oy"; sleep 2; dump_ui
  after=$(ui_sig)
  if [ "$before" != "$after" ]; then echo "$label: override coords worked" >> "$OUT/tap-space.log"; return 0; fi
  echo "$label: override unchanged, trying physical" >> "$OUT/tap-space.log"
  timeout 60 adb shell input tap "$px" "$py"; sleep 2; dump_ui
  after=$(ui_sig)
  if [ "$before" != "$after" ]; then echo "$label: physical coords worked" >> "$OUT/tap-space.log"; return 0; fi
  echo "$label: neither coordinate space changed the screen" >> "$OUT/tap-space.log"
  return 1
}

dump_ui() {
  adbq shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adbq shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adbq pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
}
ensure_app() {
  local tries=0 focus
  while [ "$tries" -lt 3 ]; do
    focus=$(timeout 60 adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus || true)
    if printf '%s' "$focus" | grep -q "$PKG"; then return 0; fi
    echo "not foreground (${focus:-none}); starting app"
    timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
    sleep 6
    tries=$((tries + 1))
  done
  return 1
}
shot() {
  local name="$1" need="${2:-}" sd
  ensure_app || { echo "::error::$name: app not foreground"; BAD=$((BAD+1)); }
  dump_ui
  if [ -n "$need" ] && ! grep -q -F -- "$need" "$OUT/ui.xml"; then
    echo "::error::$name: screen does not contain '$need'"
    cp "$OUT/ui.xml" "$OUT/rejected/FAIL_$name.xml" 2>/dev/null
    timeout 90 adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
    BAD=$((BAD+1)); return 1
  fi
  local bad
  for bad in "free" "Free" "مجاني" "gratis" "Gratis" "price" "Price" "سعر" "Test Ad" "No ad manager" "لا يوجد مدير" "Developed by RoidNet"; do
    if grep -q -F -- "$bad" "$OUT/ui.xml"; then
      echo "::error::$name: screen text contains banned '$bad'"
      cp "$OUT/ui.xml" "$OUT/rejected/BANNED_$name.xml" 2>/dev/null
      BAD=$((BAD+1)); return 1
    fi
  done
  timeout 90 adb exec-out screencap -p > "$OUT/$name.png" 2>/dev/null
  cp "$OUT/ui.xml" "$OUT/$name.xml" 2>/dev/null
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$name.png" 2>/dev/null || true)
  if [ -n "$sd" ] && awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
    echo "::error::$name: flat frame (sd=$sd)"; BAD=$((BAD+1))
  fi
  echo "shot $name (sd=${sd:-n/a})"
}
tap_any() {
  local cands="$1" needle xy
  dump_ui
  while IFS= read -r needle; do
    [ -z "$needle" ] && continue
    # uiautomator writes the hierarchy as one line: split nodes first, or
    # every match returns the root node's bounds and taps screen centre.
    xy=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | grep -i -F -- "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    if [ -n "$xy" ]; then
      echo "tap '$needle' -> $xy"
      tap_point "${xy%% *}" "${xy##* }" "$needle" && return 0
      return 1
    fi
  done < <(printf '%s\n' "$cands" | tr '|' '\n')
  echo "MISS: $cands"; return 1
}
# tap_until <candidates> <string unique to the target screen>
tap_until() {
  local cands="$1" expect="$2" i=0
  while [ "$i" -lt 2 ]; do
    tap_any "$cands" || true
    sleep 2
    dump_ui
    if grep -q -F -- "$expect" "$OUT/ui.xml"; then echo "reached '$expect'"; return 0; fi
    i=$((i + 1)); echo "retry $i for '$expect'"
  done
  echo "::error::never reached '$expect' (via: $cands)"; BAD=$((BAD + 1)); return 1
}
tap_frac() {
  local w h x y sx sy
  read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }')
  read -r sx sy < <(phys_scale)
  x=$(awk -v w="$w" -v f="$1" 'BEGIN{printf "%d", w*f}')
  y=$(awk -v h="$h" -v f="$2" 'BEGIN{printf "%d", h*f}')
  echo "tap frac $1,$2 -> $x $y"
  tap_point "$x" "$y" "frac-$1-$2" || true
}
set_size() { adbq shell wm size "$1" >/dev/null 2>&1; adbq shell wm density "$2" >/dev/null 2>&1; sleep 3; }
restart_app() {
  adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1
  timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 7
  ensure_app || true
}

adbq shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adbq shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adbq uninstall "$PKG" >/dev/null 2>&1
adbq install "$APK" || { echo "::error::install failed"; exit 1; }
# No network: the ad SDK cannot fetch a creative, so no test-ad banner and no
# interstitial can appear inside a store frame.
adbq shell cmd connectivity airplane-mode enable >/dev/null 2>&1 || adbq shell settings put global airplane_mode_on 1 >/dev/null 2>&1
adbq shell svc wifi disable >/dev/null 2>&1
adbq shell svc data disable >/dev/null 2>&1
adbq logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG at $(date -u +%H:%M:%S) ====="
  if [ "$LANG" = "ar" ]; then
    START_PRACTICE="افتح المحطة"; Q1="السؤال 1 من"; EXAM="اختبار ميداني بوقت"; EXAM_FACT="اختبار ميداني"
    REVIEW="مراجعة ما بعد المهمة"; REVIEW_T="مراجعة ما بعد المهمة"; PROGRESS="مراجعة ما بعد المهمة"; READY="جاهزيتك"; LANG_PICK="العربية"
    SUBMIT="تحقق|أرسل|أظهر الإجابة"; WHY="لماذا كل إجابة"; FLAG_MARK="السؤال 1 من"
    CASE_STUDY="ابدأ التدريب"; WEAK_DRILL="ابدأ التدريب"; START_FLAGGED="ابدأ التدريب"
  else
    START_PRACTICE="Open station"; Q1="Question 1 of"; EXAM="Timed field test"; EXAM_FACT="Timed field test"
    REVIEW="After-action review"; REVIEW_T="After-action review"; PROGRESS="After-action review"; READY="Correct"; LANG_PICK="English"
    SUBMIT="Check|Submit|Show answer"; WHY="Why each answer"; FLAG_MARK="Question 1 of"
    CASE_STUDY="Start drill"; WEAK_DRILL="Start drill"; START_FLAGGED="Start drill"
  fi
  adbq shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_onboarding"
  tap_any "Skip|تخطي" || true
  # Onboarding finishes by awaiting the entitlement check with a 4 s timeout;
  # force-stopping before that leaves the app un-onboarded and the next start
  # lands back on onboarding instead of home.
  sleep 9
  restart_app                      # the post-onboarding paywall shows once only
  check_screen "$START_PRACTICE" "${LANG}_home_first"
  # settings gear sits at the top-right of the home app bar
  tap_frac 0.94 0.084
  sleep 2
  check_screen "Language|اللغة" "${LANG}_settings_open"
  if [ "$LANG" = "ar" ]; then
    for X in 0.49 0.52 0.46; do
      tap_frac "$X" 0.214; sleep 3; dump_ui
      if grep -q -F -- "اللغة" "$OUT/ui.xml"; then break; fi
      echo "language still not Arabic after x=$X"
    done
  else
    tap_frac 0.23 0.214; sleep 3
  fi
  check_screen "$START_PRACTICE" "${LANG}_language_set"
  adbq shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app || true

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    restart_app
    check_screen "$START_PRACTICE" "${TAG}_10_home"
    tap_until "$START_PRACTICE" "$Q1" || true
    sleep 2
    shot "${TAG}_20_quiz" "$Q1"
    tap_frac 0.5 0.55
    shot "${TAG}_21_quiz_selected" "$Q1"
    tap_any "$SUBMIT" || true
    sleep 2
    shot "${TAG}_22_rationale" "$WHY"
    adb shell input swipe 500 1600 500 700 400; sleep 2
    shot "${TAG}_23_rationale_scrolled"
    go_home "$START_PRACTICE" || true
    tap_until "$EXAM" "$EXAM_FACT" || true
    shot "${TAG}_30_exam" "$EXAM_FACT"
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_40_review" "$REVIEW_T"
    tap_until "$PROGRESS" "$READY" || true
    shot "${TAG}_50_progress" "$READY"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled" "$READY"
    go_home "$START_PRACTICE" || true
    tap_until "$CASE_STUDY" "$FLAG_MARK" || true
    shot "${TAG}_13_nextgen" "$FLAG_MARK"
    go_home "$START_PRACTICE" || true
    tap_until "$WEAK_DRILL" "$FLAG_MARK" || true
    shot "${TAG}_14_weak" "$FLAG_MARK"
    go_home "$START_PRACTICE" || true
    tap_until "$REVIEW" "$REVIEW_T" || true
    tap_until "$START_FLAGGED" "$FLAG_MARK" || true
    shot "${TAG}_41_flagged" "$FLAG_MARK"
  done
done

adbq shell wm size reset >/dev/null 2>&1
adbq shell wm density reset >/dev/null 2>&1
echo "--- crash check ---"
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in '"$PKG" >/dev/null; then
  echo "::error::FATAL or ANR in logcat"; BAD=$((BAD + 1))
else
  echo "OK: no FATAL/ANR"
fi
echo "--- totals: $(ls "$OUT" | wc -l) files, $BAD problems, $(ls "$OUT/rejected" | wc -l) rejected ---"
if [ "$BAD" -gt 0 ]; then exit 1; fi
exit 0
