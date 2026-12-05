#!/bin/bash
# FMP_Tuition GUI verification with the full 4D application (not headless):
#   1. runtime capture of every screen form (dialog_screenshot_with_data
#      chain: On Load runs, real data, FORM SCREENSHOT from inside the form)
#   2. smoke test of the real path: Start -> hub -> each tile's statement in
#      the hub's form context, window-size vs canvas check, billing flow
# Output: output/gui/*.png, output/gui/smoke.json; ends with RESULT: PASS|FAIL.
#
# Precautions so that no run can block the desktop:
#   * a scratch copy outside ~/Downloads (TCC prompt), the harness methods
#     (dev/gui/*.4dm) exist only there
#   * 4D launched with `open -g -n` (background, new instance, no focus theft)
#   * a global ON ERR CALL logs runtime errors instead of showing a modal
#   * a 4D-side guard worker quits after 60-90 s whatever happens
#   * a shell deadline, then SIGKILL of the PIDs whose command line holds
#     this run's scratch path — never `pkill 4D`, never another session's 4D
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${APP:-/Applications/4D 21.2/4D.app}"
TOOL4D="${TOOL4D:-/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d}"
SCHEME="${SCHEME:-light}"   # light | dark (SET APPLICATION COLOR SCHEME in the harness)
OUT="${OUT:-$ROOT/output/gui}"
FORMS="${FORMS:-Home Students StudentDetail Courses Materials Charges TuitionRegister MaterialPurchase Batches Invoice About}"
FAILS=0
fail() { echo "GUI FAIL: $*"; FAILS=$((FAILS+1)); }

# A GUI 4D launched while the console is locked never opens the project:
# no window, 0 % CPU, the startup method (and its quit guard) never runs.
# Detect it up front instead of waiting for every deadline (FINDINGS.md).
locked=$(swift -e 'import CoreGraphics; let d = CGSessionCopyCurrentDictionary() as? [String: Any]; print((d?["CGSSessionScreenIsLocked"] as? Bool) == true ? 1 : 0)' 2>/dev/null)
if [ "$locked" = "1" ]; then
  echo "SKIPPED: the console is locked; a GUI 4D cannot open a project until it is unlocked"
  echo "RESULT: SKIPPED"
  exit 2
fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/fmp_tuition_gui.XXXXXX")"
PROJ="$WORK/Project/FMP_Tuition.4DProject"
rsync -a --exclude Data --exclude Logs --exclude 'userPreferences.*' "$ROOT/Project" "$ROOT/Resources" "$WORK/"
cp "$ROOT"/dev/gui/*.4dm "$WORK/Project/Sources/Methods/"
mkdir -p "$WORK/Data" "$WORK/shots" "$OUT"
echo "$SCHEME" > "$WORK/shots/scheme.txt"
echo "4D: $("$APP/Contents/MacOS/4D" --version 2>&1)  scheme: $SCHEME  work: $WORK"

# seeded data file (tool4d), shared by every capture
"$TOOL4D" --project "$PROJ" --data "$WORK/Data/data.4DD" --create-data --skip-onstartup \
  --startup-method gui_seed 2>&1 | grep -v IndexManager

ours() { pgrep -f "$WORK/Project" ; }

# run one GUI 4D instance and wait for it to quit by itself (deadline $1 s)
run4d() {
  local deadline=$1; shift
  # a 4D started while the previous instance still holds the data file exits
  # at once with no output (4dcli): wait for the lock to be released
  local w=0
  while lsof "$WORK/Data/data.4DD" >/dev/null 2>&1 && [ $w -lt 30 ]; do sleep 1; w=$((w+1)); done
  sleep 1
  open -g -n -a "$APP" --stdout "$WORK/stdout.log" --stderr "$WORK/stderr.log" --args \
    --project "$PROJ" --data "$WORK/Data/data.4DD" --skip-onstartup "$@"
  local t=0
  sleep 2
  while [ -n "$(ours)" ] && [ $t -lt "$deadline" ]; do sleep 1; t=$((t+1)); done
  if [ -n "$(ours)" ]; then
    local pids; pids=$(ours | tr '\n' ' ')
    echo "  deadline: killing $pids"
    for p in $pids; do kill -9 "$p" 2>/dev/null; done
    sleep 2
    return 1
  fi
  return 0
}

for f in $FORMS; do
  rm -f "$WORK/shots/$f.png"
  for attempt in 1 2; do  # one retry: a launch can vanish without output (see run4d)
    run4d 75 --startup-method dialog_screenshot_with_data --user-param "$f:1::gui_factory:/PACKAGE/shots/$f.png" \
      || echo "  $f: attempt $attempt did not quit by itself"
    [ -s "$WORK/shots/$f.png" ] && break
    echo "  $f: attempt $attempt produced no capture"
  done
  if [ -s "$WORK/shots/$f.png" ]; then
    cp "$WORK/shots/$f.png" "$OUT/$f.png"; echo "  captured $f"
  else fail "$f: no capture"; fi
done

for attempt in 1 2; do  # same retry as the captures
  rm -f "$WORK/shots/smoke.json"
  run4d 120 --startup-method gui_smoke || echo "  smoke: attempt $attempt did not quit by itself"
  grep -q '"done"' "$WORK/shots/smoke.json" 2>/dev/null && break
  echo "  smoke: attempt $attempt did not finish"
done
cp "$WORK"/shots/smoke* "$OUT/" 2>/dev/null
if [ -s "$WORK/shots/smoke.json" ]; then
  python3 -I "$ROOT/dev/check_smoke.py" "$WORK/shots/smoke.json" || fail "smoke assertions"
else fail "smoke: no smoke.json"; fi

# FORM SCREENSHOT returns RGBA: in dark appearance the page and native
# controls are partly transparent, so composite onto the window background
# before anyone looks at them (4dcli, "Transparent Window Background")
python3 "$ROOT/.agents/skills/4dcli/scripts/flatten_screenshot.py" "$SCHEME" "$OUT"/*.png >/dev/null \
  || echo "  (flatten skipped: Pillow not available)"

if [ -s "$WORK/shots/errors.log" ]; then fail "runtime errors (logged instead of dialogs):"; cat "$WORK/shots/errors.log"; fi
grep -h -E 'ERROR|GUARD' "$WORK"/stderr.log 2>/dev/null | head -20
[ -z "$(ours)" ] || fail "4D instance still running"
echo
if [ $FAILS -eq 0 ]; then echo "RESULT: PASS"; else echo "RESULT: FAIL ($FAILS)"; fi
[ $FAILS -eq 0 ]
