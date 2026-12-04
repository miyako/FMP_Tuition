#!/bin/bash
# FMP_Tuition test gate: static checks + headless acceptance suite.
# Ends with a greppable "RESULT: PASS" / "RESULT: FAIL" line.
#
#   dev/run-tests.sh                 # static gates + tool4d suite
#   ENGINE=4d dev/run-tests.sh       # suite under the licensed 4D --headless instead
#
# TOOL4D / FOURD override the binaries (defaults: 4D 21.2 LTS installs).
# The suite runs on a scratch copy outside ~/Downloads (TCC-guarded folders
# can block a 4D launch behind an invisible permission prompt) with a fresh
# data file, under a hard timeout, so no run can leave a dialog on screen.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
AG="$ROOT/.agents"
TOOL4D="${TOOL4D:-/Applications/4D 21.2 LTS (100695)/tool4d.app/Contents/MacOS/tool4d}"
FOURD="${FOURD:-/Applications/4D 21.2/4D.app/Contents/MacOS/4D}"
ENGINE="${ENGINE:-tool4d}"
FAILS=0
fail() { echo "GATE FAIL: $*"; FAILS=$((FAILS+1)); }
ok() { echo "GATE ok: $*"; }

cd "$ROOT"

# --- 1. catalog: DTD + duplicate UUIDs -------------------------------------
if "$ROOT/tools/4dcatalog/xmllint" --noout --nonet --dtdvalid "$AG/schemas/4dcatalog/base.dtd" \
     Project/Sources/catalog.4DCatalog 2>/dev/null; then ok "catalog DTD"; else fail "catalog DTD"; fi
dups=$(grep -oE '<(base|table|field|index|relation) [^>]*uuid="[^"]*"' Project/Sources/catalog.4DCatalog \
  | grep -oE ' uuid="[^"]*"' | sort | uniq -d)
[ -z "$dups" ] && ok "catalog UUIDs unique" || fail "duplicate catalog UUIDs: $dups"

# --- 2. forms: schema, wiring, documented rules, audit, overlap -------------
for f in Project/Sources/Forms/*/form.4DForm; do
  out=$("$ROOT/tools/4dform/boon" "$AG/schemas/4dform/formsSchema.json" "$f" 2>&1) \
    || { fail "schema $f"; echo "$out" | head -20; }
done
ok "form schema pass done"
python3 -I "$AG/skills/4dform/scripts/check_object_methods.py" Project/Sources/Forms >/dev/null \
  && ok "object methods wired" || { fail "object method wiring"; python3 -I "$AG/skills/4dform/scripts/check_object_methods.py" Project/Sources/Forms; }
python3 -I "$AG/skills/4dform/scripts/check_documented_rules.py" Project/Sources/Forms >/tmp/fmp_tuition_rules.$$ 2>&1 \
  && ok "documented form rules" || { fail "documented form rules"; cat /tmp/fmp_tuition_rules.$$; }
rm -f /tmp/fmp_tuition_rules.$$
python3 -I "$AG/skills/4dform/scripts/form_audit.py" Project/Sources/Forms/*/form.4DForm --project . \
  && ok "form audit" || fail "form audit"
for f in Project/Sources/Forms/*/form.4DForm; do
  python3 -I "$AG/skills/4dform/scripts/form_layout_calc.py" --form "$f" >/dev/null 2>&1 \
    || { fail "overlaps $f"; python3 -I "$AG/skills/4dform/scripts/form_layout_calc.py" --form "$f" | grep -iA3 overlap | head -20; }
done
ok "overlap pass done"

# --- 3. code gates ----------------------------------------------------------
# DIALOG only in the window helpers (async DIALOG without a window = dead button)
bad=$(grep -rln 'DIALOG(' Project/Sources --include=*.4dm | grep -vE '/(Start|OpenWindow|OpenModal|gui_[A-Za-z_]+)\.4dm$')
[ -z "$bad" ] && ok "DIALOG only in window helpers" || fail "DIALOG outside helpers: $bad"
# no invented token suffixes (tokenizedText false)
tok=$(grep -rnoE ':C[0-9]+\b|:K[0-9]+:[0-9]+' Project/Sources --include=*.4dm)
[ -z "$tok" ] && ok "no token suffixes" || fail "token suffixes: $tok"
# lowercase mm in a date pattern is minutes (FINDINGS)
mm=$(grep -rnE 'String\([^;]*;[^)]*"[^"]*yyyy[^"]*mm' Project/Sources --include=*.4dm)
[ -z "$mm" ] && ok "date patterns use MM" || fail "yyyy..mm date pattern: $mm"
lsp=$("$ROOT/tools/4dlsp/tool4d-lsp-stdio" check-syntax --workspace Project/ --tool "$TOOL4D" 2>&1)
errs=$(echo "$lsp" | grep -E ':[0-9]+:[0-9]+: error:')
warns=$(echo "$lsp" | grep -E ':[0-9]+:[0-9]+: warning:')
[ -z "$errs" ] && ok "LSP check-syntax: 0 errors" || { fail "LSP errors"; echo "$errs"; }
[ -n "$warns" ] && echo "$warns" | sed 's/^/  LSP /'

# --- 4. headless acceptance suite -------------------------------------------
WORK="$(mktemp -d "${TMPDIR:-/tmp}/fmp_tuition.XXXXXX")"
mkdir -p "$WORK/Data"
rsync -a --exclude Data --exclude Logs --exclude userPreferences.* "$ROOT/Project" "$ROOT/Resources" "$WORK/"
if [ "$ENGINE" = "4d" ]; then BIN="$FOURD"; EXTRA=(--headless); else BIN="$TOOL4D"; EXTRA=(); fi
echo "engine: $("$BIN" --version 2>&1)  work: $WORK"
timeout -k 5 300 "$BIN" ${EXTRA[@]+"${EXTRA[@]}"} --project "$WORK/Project/FMP_Tuition.4DProject" \
  --data "$WORK/Data/data.4DD" --create-data --skip-onstartup --startup-method test_all \
  >"$WORK/stdout.log" 2>"$WORK/stderr.log"
rc=$?
cat "$WORK/stdout.log"
grep -vE '^\s*$' "$WORK/stderr.log" | sed 's/^/  stderr: /'
[ $rc -eq 0 ] || fail "engine exit code $rc (124 = timeout)"
grep -q '^RESULT: PASS' "$WORK/stdout.log" "$WORK/stderr.log" && ok "suite RESULT: PASS" || fail "suite did not report RESULT: PASS"
grep -qE '^ERROR in |^FAIL ' "$WORK/stdout.log" "$WORK/stderr.log" && fail "runtime errors or failed assertions reported"
ls -la "$WORK/output" 2>/dev/null | sed 's/^/  /'
mkdir -p "$ROOT/output" && cp -f "$WORK/output/"*.pdf "$ROOT/output/" 2>/dev/null

# --- 5. headless render of every form (FORM LOAD + On Load method + FORM SCREENSHOT)
# runs each form's real loader against seeded data with no window: catches
# runtime errors in form logic that would be modal dialogs in the GUI
RW="$WORK/render"
mkdir -p "$RW/Data"
rsync -a "$ROOT/Project" "$ROOT/Resources" "$RW/"
cp "$ROOT"/dev/gui/*.4dm "$RW/Project/Sources/Methods/"
timeout -k 5 300 "$TOOL4D" --project "$RW/Project/FMP_Tuition.4DProject" --data "$RW/Data/data.4DD" \
  --create-data --skip-onstartup --startup-method render_all >"$RW/stdout.log" 2>"$RW/stderr.log"
n=$(grep -c '^rendered ' "$RW/stdout.log")
[ "$n" -eq 11 ] && ok "headless render: $n forms" || fail "headless render: $n/11 forms"
if grep -qE '^ERROR' "$RW/stdout.log" "$RW/stderr.log"; then
  fail "runtime errors in form loaders"; grep -hE '^ERROR' "$RW/stdout.log" "$RW/stderr.log" | sort -u | head
fi
mkdir -p "$ROOT/output/render" && cp -f "$RW"/shots/*.png "$ROOT/output/render/" 2>/dev/null

# --- 6. whole-project compile (type checks interpretation and the LSP forgive)
rm -f "$RW/compile.json"
timeout -k 5 300 "$TOOL4D" --project "$RW/Project/FMP_Tuition.4DProject" --dataless --skip-onstartup \
  --startup-method compile_check >"$RW/compile.log" 2>&1
grep -E '^COMPILE (error|warning)' "$RW/compile.log" | sed 's/^/  /'
grep -q '^COMPILE: PASS' "$RW/compile.log" && [ -s "$RW/compile.json" ] && ok "Compile project: success" \
  || fail "Compile project"

echo
if [ $FAILS -eq 0 ]; then echo "RESULT: PASS"; else echo "RESULT: FAIL ($FAILS gate(s))"; fi
[ $FAILS -eq 0 ]
