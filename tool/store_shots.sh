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
# English only: the exam and its question bank are English, so a translated
# frame would show English questions under a translated interface. See
# store/NOTES-asvabprep-set.md.
LANGS="${1:-en}"
SIZES="${SIZES:-1290x2796:480}"
BAD=0
MISS=0


# Signature of what is on screen, ignoring the status-bar clock, so a tap can
# be checked for having changed anything at all.
# A label match has to be inside an attribute VALUE. grep -F over the raw dump
# matches attribute names as well, and every node carries checkable="false" and
# clickable="false": a search for "Check" therefore matches the root node, and a
# search for "click" would too. That is not a hypothetical - it cost four runs in
# the pmpprep harness before the screen it kept showed the truth. Every label
# test below goes through here, including the money gate: a banned token is a
# claim only when it is written on the screen, not when it shares letters with an
# attribute name.
label_nodes() {
  grep -o '<node [^>]*>' "$OUT/ui.xml" 2>/dev/null \
    | grep -E "(text|content-desc)=\"[^\"]*$(printf '%s' "$1" | sed 's/[][\.*^$(){}?+|/]/\\&/g')"
}
label_has() {
  [ -n "$(label_nodes "$1")" ]
}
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
    if label_has "$m"; then echo "ok at $name"; return 0; fi
  done < <(printf '%s\n' "$marker" | tr '|' '\n')
  echo "MISSED waypoint $name (wanted '$marker'); screen says: $(grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | grep -v 'content-desc=""' | head -6 | tr '\n' ' ')"; MISS=$((MISS+1)); return 1; cp "$OUT/ui.xml" "$OUT/rejected/NOTAT_$name.xml" 2>/dev/null; BAD=$((BAD+1)); return 1
}

# The app must own the whole display. At tablet sizes the activity can end up
# in a freeform window over the launcher, which produced a frame of the app
# drawer in an earlier run. Compare the root node bounds with the display.
assert_fullscreen() {
  local w h root bx by
  read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }')
  dump_ui
  root=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | head -1 | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"')
  bx=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\3/')
  by=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\4/')
  if [ "${bx:-0}" = "$w" ] && [ "${by:-0}" = "$h" ]; then echo "fullscreen ok ${w}x${h}"; return 0; fi
  echo "::error::app not fullscreen: root ${bx}x${by} vs display ${w}x${h}"
  BAD=$((BAD+1)); return 1
}

# Android 12L+ draws the launcher's taskbar along the bottom of a large display.
# It is the launcher's window, not a system bar, so immersive mode leaves it up
# and the app's window simply ends above it. A store frame carrying the app
# drawer, Gmail, Chrome and YouTube reads as a phone someone was using.
# Store art shows the app, not the device. The status bar is the visible defect:
# two frames of the same screen that disagree about what time it is. Immersive
# hides the status bar and the navigation bar; the author's preference if a bar
# is ever wanted is 9:41 with a full battery, but absent is the default and
# nobody should have to remember that. Fleet-wide, not this app's choice.
hide_bars() {
  # Quoted, because the value crosses into the device shell: sent bare, the
  # remote shell expands the * into its working directory's file names and the
  # setting stores garbage while the harness still says it set it.
  adbq shell settings put secure immersive_mode_confirmations confirmed >/dev/null 2>&1
  adbq shell "settings put global policy_control 'immersive.full=*'" >/dev/null 2>&1
  sleep 2
  got=$(adbq shell settings get global policy_control | tr -d '\r')
  if [ "$got" != "immersive.full=*" ]; then
    echo "::error::bars: policy_control reads '$got', not 'immersive.full=*'"
    BAD=$((BAD+1))
    return 1
  fi
  # The policy is read when a window is created, so an app that is already up
  # keeps the bars it was born with. Restart under the policy.
  restart_app >/dev/null 2>&1 || true
  sleep 8
  echo "  bars: policy_control reads immersive.full=*, app restarted under it"
}

taskbar_visible() {
  adbq shell dumpsys window windows 2>/dev/null | grep -qiE 'Window\{[^}]*(Taskbar|taskbar)' && return 0
  return 1
}
kill_taskbar() {
  adbq shell settings put global enable_taskbar 0 >/dev/null 2>&1
  adbq shell settings put secure taskbar_enabled 0 >/dev/null 2>&1
  for o in com.android.internal.systemui.navbar.taskbar \
           com.google.android.apps.nexuslauncher.taskbar; do
    adbq shell cmd overlay disable "$o" >/dev/null 2>&1
  done
  sleep 2
  if taskbar_visible; then
    # The taskbar belongs to the launcher process, so stopping that process takes
    # the taskbar with it. Disabling the package does too, and it was the first
    # attempt, but the system then falls back to "Pixel is starting..." and the
    # app can come up behind it. A force-stop leaves the launcher installed and
    # restartable.
    echo "  taskbar still up after settings and overlays: stopping its window owner"
    adbq shell am force-stop com.google.android.apps.nexuslauncher >/dev/null 2>&1
    sleep 3
  fi
  if taskbar_visible; then echo "::warning::launcher taskbar is still on screen"; else echo "  taskbar: off"; fi
}
# The dump's first node is the display, so it proves nothing about the app. The
# second is the app's own content: if it stops short of the display by more than
# a navigation bar, something else owns the bottom of the frame.
BOTTOM_GATE_PX="${BOTTOM_GATE_PX:-100}"
assert_app_owns_bottom() {
  local tag="$1" w="${2:-}" h="${3:-}" bottom gap uix="${UIX:-$OUT/ui.xml}"
  if [ -z "$w" ] || [ -z "$h" ]; then
    read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
      /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
      /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
      END { if (ow != "") print ow, oh; else print pw, ph }')
  fi
  bottom=$(grep -o '<node [^>]*>' "$uix" | sed -n '2p' \
    | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' \
    | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\4/')
  if [ -z "$w" ] || [ -z "$h" ]; then
    echo "::error::$tag: could not read the display size, so the frame cannot be measured"
    [ -n "${GATE_SELFTEST:-}" ] || BAD=$((BAD+1)); return 1
  fi
  [ -n "$bottom" ] || { echo "::error::$tag: could not measure the app content"; [ -n "${GATE_SELFTEST:-}" ] || BAD=$((BAD+1)); return 1; }
  gap=$((h - bottom))
  if [ "$gap" -gt "$BOTTOM_GATE_PX" ]; then
    # In the selftest the refusal IS the pass, so it must not annotate the run
    # with an error: run 51456411797 printed "gate control: a full-height frame is
    # accepted" and then a red ::error:: from this line, which reads as a broken
    # gate when it is the gate working.
    if [ -n "${GATE_SELFTEST:-}" ]; then
      echo "  $tag: refused, as the control requires (${gap}px above the display)"
    else
      echo "::error::$tag: app content ends ${gap}px above the display (${bottom} of ${h}) - a taskbar or bar is over the bottom of the frame"
      cp "$uix" "$OUT/rejected/BOTTOM_$tag.xml" 2>/dev/null
      BAD=$((BAD+1))
    fi
    return 1
  fi
  return 0
}
# A gate that has never been seen refusing is a line in a log, not a gate.
gate_selftest() {
  local dir="$OUT/selftest" rc=0
  mkdir -p "$dir"
  printf '%s' '<hierarchy rotation="0"><node bounds="[0,0][1000,2000]" class="android.widget.FrameLayout" package="x"/><node bounds="[0,0][1000,2000]" class="android.widget.LinearLayout" package="x"/></hierarchy>' > "$dir/full.xml"
  printf '%s' '<hierarchy rotation="0"><node bounds="[0,0][1000,2000]" class="android.widget.FrameLayout" package="x"/><node bounds="[0,0][1000,1880]" class="android.widget.LinearLayout" package="x"/></hierarchy>' > "$dir/taskbar.xml"
  GATE_SELFTEST=1
  if UIX="$dir/full.xml" assert_app_owns_bottom selftest_full 1000 2000; then
    echo "  gate control: a full-height frame is accepted"
  else
    echo "::error::gate control: the bottom gate refused a full-height frame"; rc=1
  fi
  if UIX="$dir/taskbar.xml" assert_app_owns_bottom selftest_taskbar 1000 2000; then
    echo "::error::gate control: the bottom gate ACCEPTED a 120px taskbar gap, so it is not measuring the frame"; rc=1
  else
    echo "  gate control: a 120px gap is refused, as it must be"
  fi
  unset GATE_SELFTEST
  return "$rc"
}

# Return to the home screen: BACK until the home marker is on screen. One BACK
# is not enough when the quiz is two routes deep, and a missed return makes
# every later tab tap miss silently.
# Leave the settings screen with BACK until the home marker is on screen, then
# leave the dump in place for the caller. A nav tap cannot be trusted here: the
# bottom-nav labels collide with settings headers ("Mission" against "MISSION:
# ENLISTMENT"), and a tap that lands on a header changes nothing while looking
# like it worked.
leave_settings_home() {
  local marker="$1" name="$2" i=0
  while [ "$i" -lt 4 ]; do
    dump_ui
    if label_has "$marker"; then echo "home reached after $i back(s)"; return 0; fi
    timeout 60 adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app >/dev/null 2>&1 || restart_app
    i=$((i + 1))
  done
  echo "MISSED waypoint $name (wanted '$marker' after BACK); screen says: $(grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | grep -v 'content-desc=""' | head -6 | tr '\n' ' ')"
  cp "$OUT/ui.xml" "$OUT/rejected/NOTAT_$name.xml" 2>/dev/null; MISS=$((MISS+1)); BAD=$((BAD+1))
  return 1
}
go_home() {
  local marker="$1" i=0
  while [ "$i" -lt 4 ]; do
    dump_ui
    if label_has "$marker"; then return 0; fi
    timeout 60 adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    i=$((i + 1))
  done
  echo "MISSED go_home (marker '$marker')"; MISS=$((MISS+1)); return 1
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
  local i=0
  while [ "$i" -lt 3 ]; do
    adbq shell rm -f /sdcard/ui.xml >/dev/null 2>&1
    adbq shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
    adbq pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
    # A dump that never landed leaves the previous screen's file in place, and
    # every check after it then reads the wrong screen - or an empty one - and
    # reports a MISS that is really a failed dump. Run 51456411797 reported
    # "none of [Your route to enlistment] on screen" against a blank pull while
    # the app was still painting its first frame.
    if grep -q '<hierarchy' "$OUT/ui.xml" 2>/dev/null; then return 0; fi
    i=$((i + 1)); sleep 2
  done
  echo "::warning::uiautomator dump produced no hierarchy"
  return 1
}
# wait_screen <marker|a|b> [seconds]: poll until one of the markers is up.
# A cold start on this emulator takes tens of seconds to paint, and an assertion
# that runs into a black screen is a MISS about the harness, not about the app.
wait_screen() {
  local marker="$1" limit="${2:-60}" i=0
  while [ "$i" -lt "$limit" ]; do
    if need_any "$marker" >/dev/null 2>&1; then
      echo "  ready after ${i}s: $(printf '%s' "$marker" | tr '|' '\n' | head -1)"
      return 0
    fi
    sleep 2; i=$((i + 2))
  done
  echo "::warning::nothing on screen after ${limit}s (wanted $marker)"
  return 1
}
ensure_app() {
  local tries=0 focus
  while [ "$tries" -lt 4 ]; do
    focus=$(timeout 60 adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus || true)
    if printf '%s' "$focus" | grep -q "$PKG"; then return 0; fi
    # The immersive-mode confirmation is a system bubble that takes focus the
    # first time an app hides the bars, and it does not go away on its own. Run
    # 51473759302 had it in mCurrentFocus on every launch: the app was running
    # behind it the whole time, so nothing was ever on screen and every check
    # after it reported a MISS about a screen that had not been allowed to draw.
    if printf '%s' "$focus" | grep -q "ImmersiveModeConfirmation"; then
      echo "  immersive-mode confirmation holds focus; dismissing it"
      tap_any "Got it|GOT IT|OK" >/dev/null 2>&1 || adbq shell input keyevent KEYCODE_BACK >/dev/null 2>&1
      sleep 3
      continue
    fi
    echo "not foreground (${focus:-none}); starting app"
    timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
    sleep 6
    tries=$((tries + 1))
  done
  return 1
}
# shot <name> [needed text] [soft]
# soft marks a candidate frame: one of several answers that could stand for the
# same screen. A candidate the money gate refuses is dropped, not fatal, because
# the set needs one answered frame and not this particular one - run 51481074929
# was green everywhere except a single candidate whose explanation contained
# "% off", which is a percentage in a question, not a claim the app makes. The
# coverage check below still fails the run if no answered frame survives.
shot() {
  local name="$1" need="${2:-}" soft="${3:-}" sd
  ensure_app || { echo "::error::$name: app not foreground"; BAD=$((BAD+1)); }
  dump_ui
  if [ -n "$need" ] && ! label_has "$need"; then
    echo "::error::$name: screen does not contain '$need'"
    cp "$OUT/ui.xml" "$OUT/rejected/FAIL_$name.xml" 2>/dev/null
    timeout 90 adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
    BAD=$((BAD+1)); return 1
  fi
  local bad
  # Two lists, because the rule is about claims and not vocabulary: a currency
  # amount inside a question stem is the subject matter of an exam, while the
  # app's own pricing copy must never be in a frame. Bare "price", "discount" and
  # "free" were refusing real questions (eight answered frames in the 23:52 run),
  # so they are gone; the shapes the app's own money copy takes remain.
  for bad in \
    "Test Ad" "Ad Choices" "Sponsored" "No ad manager" "لا يوجد مدير" \
    "Free trial" "free trial" "Go Pro" "Upgrade to" "Subscribe" "subscription" \
    "per week" "per month" "per year" "% off" "Save 50" "Save 40" "limited offer" \
    "Pro is active" "Pro مفعّل" "مجان" "gratis" "Gratis" "GRATIS" "سعر" "اشترك" "RoidNet"; do
    if label_has "$bad"; then
      cp "$OUT/ui.xml" "$OUT/rejected/BANNED_$name.xml" 2>/dev/null
      if [ -n "$soft" ]; then
        echo "  $name: dropped, the screen carries '$bad'"
        return 1
      fi
      echo "::error::$name: screen text contains banned '$bad'"
      BAD=$((BAD+1)); return 1
    fi
  done
  assert_app_owns_bottom "$name" || return 1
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
    xy=$(label_nodes "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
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
    if label_has "$expect"; then echo "reached '$expect'"; return 0; fi
    i=$((i + 1)); echo "retry $i for '$expect'"
  done
  echo "MISSED: never reached '$expect' (via: $cands)"; MISS=$((MISS + 1)); return 1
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
set_size() { adbq shell wm size "$1" >/dev/null 2>&1; adbq shell wm density "$2" >/dev/null 2>&1; sleep 3; kill_taskbar; }
restart_app() {
  adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1
  timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 7
  ensure_app || true
}

# ---- asvabprep helpers -------------------------------------------------
# need_any <a|b|c>: at least one of these strings is on screen.
need_any() {
  local n
  dump_ui
  while IFS= read -r n; do
    [ -z "$n" ] && continue
    if label_has "$n"; then echo "ok: $n"; return 0; fi
  done < <(printf '%s\n' "$1" | tr '|' '\n')
  echo "MISS: none of [$1] on screen"; return 1
}
# tap_clickable <min_y_frac> <index>: taps the index-th clickable node whose
# centre sits below min_y_frac of the screen height, top to bottom. The answer
# buttons are the only large clickable targets in the list area and they carry
# no stable label (the question bank is fixed but its wording is prose).
tap_clickable() {
  local miny="$1" idx="${2:-0}" dims xy
  dump_ui
  dims=$(timeout 60 adb shell wm size | tr -d '\r' | awk '/Override size/{split($3,b,"x"); print b[1], b[2]; f=1} /Physical size/{split($3,a,"x"); pw=a[1]; ph=a[2]} END{if(!f) print pw, ph}')
  xy=$(python3 - "$OUT/ui.xml" "$miny" "$idx" "$dims" <<'PYX'
import sys, re
xml = open(sys.argv[1], encoding='utf-8', errors='replace').read()
miny = float(sys.argv[2]); idx = int(sys.argv[3])
w, h = [int(v) for v in sys.argv[4].split()]
c = []
for n in re.findall(r'<node [^>]*>', xml):
    if 'clickable="true"' not in n:
        continue
    m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
    if not m:
        continue
    x1, y1, x2, y2 = map(int, m.groups())
    if (y2 - y1) < 40 or (x2 - x1) < 200:
        continue
    cy = (y1 + y2) / 2
    if cy < h * miny:
        continue
    c.append((cy, (x1 + x2) // 2))
c.sort()
if len(c) > idx:
    print(c[idx][1], int(c[idx][0]))
PYX
)
  if [ -z "$xy" ]; then echo "MISS: no clickable #$idx below $miny"; return 1; fi
  echo "tap clickable #$idx -> $xy"
  tap_point "${xy%% *}" "${xy##* }" "clickable-$idx" || true
}

# The app's own answer key, read out of lib/core by tool/answer_key.py. Tapping
# the option the app marks correct is behaviour, not fabricated state: a learner
# who studied answers correctly, and every score on the result frame is still the
# app's own count of taps that happened.
KEYFILE="$OUT/answer_key.tsv"
python3 tool/answer_key.py --build "$KEYFILE" 2>&1 | tail -1
keyed_answer() {
  dump_ui || return 1
  local xy
  xy=$(python3 tool/answer_key.py --pick "$OUT/ui.xml" "$KEYFILE" 2>/dev/null)
  if [ -z "$xy" ]; then return 1; fi
  tap_point "${xy%% *}" "${xy##* }" "keyed answer" || true
}
adbq shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
# Set before the first launch, not inside hide_bars: the bubble only appears the
# first time the app goes immersive, and by then it has already taken focus.
adbq shell settings put secure immersive_mode_confirmations confirmed >/dev/null 2>&1
adbq shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adbq uninstall "$PKG" >/dev/null 2>&1
adbq install "$APK" || { echo "::error::install failed"; exit 1; }
gate_selftest || BAD=$((BAD+1))
# No network: the ad SDK cannot fetch a creative, so no test-ad banner and no
# interstitial can appear inside a store frame.
adbq shell cmd connectivity airplane-mode enable >/dev/null 2>&1 || adbq shell settings put global airplane_mode_on 1 >/dev/null 2>&1
adbq shell svc wifi disable >/dev/null 2>&1
adbq shell svc data disable >/dev/null 2>&1
adbq logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG at $(date -u +%H:%M:%S) ====="
  case "$LANG" in
    ar) ONB1="مسارك نحو التجنيد"; NEXT="التالي"; START="ابدأ"; Q1="السؤال 1 من"
        SEC1="الاستدلال الحسابي"; DRILL="ابدأ التدريب"
        ANSWERED="صحيح!|ليس تمامًا"; SCORE="نتيجتك"; HOME_BTN="عودة للرئيسية"
        MOCK="اختبار ميداني"; TIMER="الوقت المتبقي"; FINISH="إنهاء"
        RESULT="ناجح|ليس بعد"; HOME_MARK="مهمتك"; HOME_NAV="المهمة"; SET_NAV="الإعدادات"; LANG_LBL="اللغة"; LANG_BTN="العربية"; SKIP="تخطي"; CLOSE="إغلاق" ;;
    es) ONB1="Tu ruta al alistamiento"; NEXT="Siguiente"; START="Empezar"; Q1="Pregunta 1 de"
        SEC1="Razonamiento aritmético"; DRILL="Empezar práctica"
        ANSWERED="¡Correcto!|No exactamente"; SCORE="Tu puntuación"; HOME_BTN="Volver al inicio"
        MOCK="Prueba de campo"; TIMER="Tiempo restante"; FINISH="Terminar"
        RESULT="Aprobado|Aún no"; HOME_MARK="Tu misión"; HOME_NAV="Misión"; SET_NAV="Ajustes"; LANG_LBL="Idioma"; LANG_BTN="Español"; SKIP="Saltar"; CLOSE="Cerrar" ;;
    *)  ONB1="Your route to enlistment"; NEXT="Next"; START="Start"; Q1="Question 1 of"
        SEC1="Arithmetic Reasoning"; DRILL="Start drill"
        ANSWERED="Correct!|Not quite"; SCORE="Your score"; HOME_BTN="Back to home"
        MOCK="Timed field test"; TIMER="Time left"; FINISH="Finish"
        RESULT="Passed|Not yet"; HOME_MARK="Your mission"; HOME_NAV="Mission"; SET_NAV="Settings"; LANG_LBL="Language"; LANG_BTN="English"; SKIP="Skip"; CLOSE="Close" ;;
  esac
  adbq shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  # The app is cleared above, so it starts on onboarding, and its first frame
  # can take a while to paint. Wait for a screen before asserting anything on it.
  wait_screen "$ONB1|$HOME_MARK" 90 || true
  # Onboarding page 1 is the only clean onboarding page: pages 2 and 3 print
  # the free-tier wording, so the guard would reject them anyway.
  if need_any "$ONB1"; then shot "${LANG}_10_onboarding" "$ONB1" || true; fi
  # Skip ends onboarding outright. Walking the three pages with Next and Start
  # was what failed on the first run: the Start tap was not seen to change the
  # screen, onboarding was never completed, and every later step ran against
  # onboarding page 1.
  tap_any "Skip|Next|Start|Finish|تخطي|التالي|ابدأ|إنهاء|Saltar|Siguiente|Empezar|Terminar" || true; sleep 10
  tap_any "Close|إغلاق|Cerrar" || true; sleep 2
  restart_app
  for i in 1 2 3; do
    if need_any "$HOME_MARK"; then break; fi
    tap_any "Skip|Next|Start|Finish|تخطي|التالي|ابدأ|إنهاء|Saltar|Siguiente|Empezar|Terminar" || true; sleep 4
  done
  # Language is switched through the app's own settings screen, and the home
  # waypoint is checked AFTER the switch, not before: a cleared app starts in
  # English, so asking for the Arabic home screen first fails by construction.
  # That is what every ar and es pass did.
  # The screen itself is never shot: it carries the developer section.
  tap_any "Settings|الإعدادات|Ajustes" || true; sleep 2
  need_any "$LANG_LBL" || true
  tap_any "$LANG_BTN" || true; sleep 3
  dump_ui; cp "$OUT/ui.xml" "$OUT/${LANG}_settings_after_lang.xml" 2>/dev/null
  # Leave settings with BACK, not by tapping the nav item. The nav label
  # "Mission"/"المهمة" also appears in the settings header "MISSION: ENLISTMENT",
  # and tap_any takes the first node that matches, which was the header: the log
  # shows tap 'Mission' -> 645 487 while the nav sits at y 2634. Every language
  # pass then sat in settings, never switched, and photographed English screens
  # under Arabic and Spanish captions.
  leave_settings_home "$HOME_MARK" "${LANG}_language_set"
  if ! label_has "$HOME_MARK"; then
    # The switch did not take: retry once through settings before capturing,
    # because frames in the wrong language must never be labelled as this one.
    tap_any "Settings|الإعدادات|Ajustes" || true; sleep 2
    tap_any "$LANG_BTN" || true; sleep 3
    leave_settings_home "$HOME_MARK" "${LANG}_language_set_retry"
    label_has "$HOME_MARK" \
      || { echo "::error::language $LANG did not switch"; BAD=$((BAD+1)); }
  fi

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    hide_bars
    restart_app
    assert_fullscreen || { adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 2; restart_app; assert_fullscreen || true; }
    check_screen "$HOME_MARK" "${TAG}_00_home"
    # Home prints the free-tier counts, so it is navigated through, never shot.
    tap_any "$SEC1" || true; sleep 3
    tap_until "$DRILL" "$Q1" || true
    sleep 3
    shot "${TAG}_20_question" "$Q1"
    # Answer the whole drill. Each answered question keeps its own candidate
    # frame, because the last one before the score screen is the best "why"
    # frame and it cannot be told apart from the walk alone.
    # Answer until the score screen appears, or ten answers, whichever comes
    # first. The drill is long - the header reads "Question 1 of 69" - and it has
    # no score screen on this build (run 51456411797 answered into one and the
    # dump that followed carried no text and no "Your score"), so walking all 69
    # costs about twenty minutes and buys nothing the answered frames do not
    # already carry. The mock exam below is where the result frame comes from.
    for i in $(seq 1 10); do
      if need_any "$SCORE"; then break; fi
      keyed_answer || tap_clickable 0.28 0 || true; sleep 1
      if need_any "$ANSWERED"; then
        shot "${TAG}_21_answered_$i" "" soft || true
        adb shell input swipe 500 1500 500 1200 300; sleep 1
        tap_any "$NEXT|$FINISH" || true; sleep 2
      else
        # One missed tap is not the end of the drill: try once more before
        # giving up, because an early break here is what leaves the result slot
        # empty in a log that otherwise looks clean.
        keyed_answer || tap_clickable 0.28 0 || true; sleep 2
        if need_any "$ANSWERED"; then
          shot "${TAG}_21_answered_$i" "" soft || true
          adb shell input swipe 500 1500 500 1200 300; sleep 1
          tap_any "$NEXT|$FINISH" || true; sleep 2
        else
          echo "no answer plate on question $i after a retry"; break
        fi
      fi
    done
    # The drill does not end on a score screen: 69 answers in, with the drill's
    # own Finish tapped, the walk lands on a screen whose dump carries no text at
    # all and no "Your score". The mock exam does have one, and it is shot below
    # as 41_mock_result. So this is a probe, not a promise: it is kept when the
    # marker is there and it is not counted as missing when it is not.
    if need_any "$SCORE"; then
      shot "${TAG}_30_result" "$SCORE" || true
    else
      echo "  drill: no score screen on this build - the mock's result is the result frame"
    fi
    tap_any "$HOME_BTN" || true; sleep 2
    restart_app
    check_screen "$HOME_MARK" "${TAG}_01_home"
    # Mock exam: the button label carries the question count.
    tap_any "$MOCK" || true; sleep 4
    if need_any "$TIMER"; then shot "${TAG}_40_mock_question" "$TIMER" || true; fi
    # Answer the whole mock, not three questions. Three taps left twenty-two
    # blank and the result frame read "0 / 25, 0%, Not yet. Keep going!" - a store
    # image that says the app's own exam gives you nothing. The mock is 25
    # questions; each one is answered from the app's key, or with the first
    # option when the question is one of the generated arithmetic families
    # (lib/core/more_questions.dart builds those with answer index 0, so the
    # correct value is the first choice).
    for i in $(seq 1 26); do
      if need_any "$RESULT"; then break; fi
      keyed_answer || tap_clickable 0.28 0 || true; sleep 1
      adb shell input swipe 500 1500 500 1200 300; sleep 1
      tap_any "$NEXT" || true; sleep 1
    done
    tap_any "$FINISH" || true; sleep 3
    if need_any "$RESULT"; then shot "${TAG}_41_mock_result" || true; fi
    adbq shell input keyevent KEYCODE_BACK; sleep 2
    go_home "$HOME_MARK" || true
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
# --- frame coverage -------------------------------------------------------
# Every shot above is taken only if its marker is on screen, and a failed
# marker is swallowed with `|| true` so the walk keeps going. That makes a
# screen that never came up look exactly like a screen that was not needed:
# the run exits green with fewer frames and nobody notices. So the run states
# what it set out to produce and fails if any of it is absent.
echo "--- frame coverage ---"
EXPECTED=""
for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  EXPECTED="$EXPECTED ${LANG}_10_onboarding"
  for S in $SIZES; do
    PX="${S%%:*}"
    EXPECTED="$EXPECTED ${LANG}_${PX}_20_question ${LANG}_${PX}_40_mock_question ${LANG}_${PX}_41_mock_result"
  done
done
MISSING=""
for f in $EXPECTED; do
  [ -f "$OUT/$f.png" ] || MISSING="$MISSING $f"
done
for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  for S in $SIZES; do
    PX="${S%%:*}"
    ls "$OUT/${LANG}_${PX}_21_answered_"*.png >/dev/null 2>&1 || MISSING="$MISSING ${LANG}_${PX}_21_answered_*"
  done
done
if [ -n "$MISSING" ]; then
  echo "::error::no capture for:$MISSING"
  echo "A screen that never came up must not look like a screen that was not needed."
  BAD=$((BAD+1))
else
  echo "OK: every expected frame exists ($(echo $EXPECTED | wc -w) named plus answered frames)"
fi

echo "--- totals: $(ls "$OUT" | wc -l) files, $BAD blocking problems, $MISS missed steps, $(ls "$OUT/rejected" | wc -l) rejected ---"
if [ "$BAD" -gt 0 ]; then exit 1; fi
exit 0
