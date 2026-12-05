# FINDINGS — porting Claris sample app 0118 (月謝管理) to 4D 21.2

Environment: macOS 27 (arm64), 4D 21.2 build 100711 (GUI and `--headless`),
tool4d 21.2 LTS build 100695, skillset miyako/skills (`dist`, mounted as
`.agents`), fmptools from skills release v0.1.8.

## What went smoothly

- **Extraction.** The download is a UTF-8-flagged zip (`App0118.zip`);
  Python `zipfile` decoded `月謝管理.fmp12` directly. `fmp2json` /
  `fmp2sqlite` read the file on the first try (no chunk-code 0x25 problem):
  7 tables, 165 records, 1 layout-only table (`ホーム`) skipped.
- **The dump reproduces the published screenshot exactly.** The 利用明細
  count line of the official screenshot — 合計 51 / 未設定 4 / 現金 15 /
  口座振込 32 / 未請求 26 / 未入金 25 / 入金済 0 / NG 0 — is asserted
  verbatim by the headless suite against the seeded data, and the billing
  rule (one 請求データ row per student × payment method, sum of the rows)
  was derived from the surviving rows (198 = 10,000 + 5,000) and asserted.
- **The skill gates caught most issues before any run:** catalog DTD + UUID
  uniqueness, form schema, object-method wiring, documented form rules,
  form audit and overlap check (3 overlaps fixed at write time), LSP
  check-syntax (validated with a negative control), a static `DIALOG(`
  gate, a token-suffix gate and a `yyyy…mm` date-pattern gate.
- **Both headless engines agree:** the 49-assertion suite passes under
  tool4d 21.2 LTS (100695) and under licensed `4D --headless` 21.2 (100711),
  including the per-student invoice printed to PDF; `Compile project`
  succeeds. A planted failure makes the harness report `RESULT: FAIL`.
- **GUI (4D 21.2, 100711):** all 11 screen forms captured at runtime with
  data, and a smoke test of the real path — `Start` → hub → each tile's
  exact `OpenWindow` statement in the hub's form context (a second click
  reuses the window), every window's size equal to its form canvas, the
  利用明細 count line on screen equal to the original screenshot, and the
  全選択 + 請求データ作成 flow in the form context (22 rows → 18 請求データ,
  未請求 4 / 未入金 47 afterwards).

## Chokepoints and failures

1. **A GUI 4D cannot open a project while the console is locked.** Every
   GUI run (`open -g -n -a "4D 21.2/4D.app" --args --project … --startup-method …`)
   hung: the process stayed alive at 0 % CPU and ~56 MB, opened neither the
   project nor the data file, showed no window, and never ran its startup
   method — so even the 4D-side quit guard (a worker that `QUIT 4D`s after
   60 s) never fired; only the shell deadline + `kill -9` of the run's own
   PID ended it. Diagnosis: `CGSessionCopyCurrentDictionary()` →
   `CGSSessionScreenIsLocked = 1` (window list showed `loginwindow` shields
   at layer 2000/2001). tool4d and `4D --headless` are unaffected (the full
   suite ran in 3 s under `4D --headless` with the screen locked).
   `dev/run-gui.sh` now checks the lock first and exits `SKIPPED` (rc 2)
   instead of burning deadlines. Once the console was unlocked the same
   script captured all 11 screen forms and passed all 20 smoke checks on
   the first run that had a display. Mind the lock key itself: when the
   console is unlocked `CGSSessionScreenIsLocked` is **absent** from the
   session dictionary, not `0` — a wait loop testing for `0` never ends;
   test for `1` (locked) instead.
2. **`JSON Parse` types a plain `"yyyy-MM-dd"` string as a Date.**
   `{"d":"2007-05-25"}` → `Value type = Is date` (an ISO timestamp with
   `T…Z` and `""` stay Text). Passing it to a `Text` parameter fails at run
   time with `[54] Argument types are incompatible`, which tool4d reports
   as a bare `[48] Syntax error` on the calling line and which aborts the
   method despite `ON ERR CALL`. LSP check-syntax and validate report
   nothing. Fix: `Seed_date($value : Variant; …)` handles Date and Text.
3. **A generated catalog without `never_null` returns Null for empty
   Text.** The structure editor's default "Map NULL values to blank
   values" is not the catalog default: without `never_null="true"` a Text
   field seeded with `""` via `fromCollection` reads back as **Null**, and
   every attribute of a new entity is Null. `If (This.fileName#"")` then
   raises `[54]` — once per list-box row in the history list (a modal
   error dialog per row in the GUI). The suite passed; only the headless
   render (item 6) exercised the computed getter. `dev/make_catalog.py`
   now writes `never_null="true"` on every non-key field, and the suite
   asserts that a new entity's text/number/boolean attributes are not Null.
4. **`FORM GET OBJECTS($names; $types)` is wrong in compiled mode.** The
   second array is the *variables* array (Pointer). Interpreted runs and
   the LSP accept a Longint array; `Compile project` rejects it
   (`Retyping the array $TYPES from array of type Long integer to variable
   of type Pointer`). The 4dform skill's snippet uses the misleading name.
5. **tool4d 21.2 LTS renders no SVG.** In `FORM SCREENSHOT` a static
   picture and a button `icon` pointing at an `.svg` render blank (no
   "Picture not found" — just nothing), and `CONVERT PICTURE($svg; ".png")`
   writes a **0-byte** PNG without an error. The hub tile icons are
   therefore PNG (1x + `@2x`, drawn by `dev/make_icons.py`).
6. **Headless runtime render: `FORM LOAD` + the form's On Load method +
   `FORM SCREENSHOT`.** Under tool4d, `FORM LOAD(name; data)` followed by
   the same project method the form's On Load calls, then
   `FORM SCREENSHOT($pict)` renders the form with live values: inputs,
   dropdowns and texts show real data. Button captions and list-box rows
   are blank in this render (the static template shows both), so it does
   not replace a GUI capture — but it found two real defects that every
   other gate passed: the right-aligned 利用明細 count line overflowing its
   field (its first 15 characters clipped), and item 3. Every form's
   On Load is now one project method (`App_formLoader` maps them) so
   `dev/gui/render_all` runs exactly the production loaders; it is gate 5
   of `dev/run-tests.sh`.
7. **A multiline input's vertical scroll bar is drawn outside its width.**
   Both the static template and the FORM LOAD render draw the CSV area of
   the history form 16 px wider than declared, past the right margin.
   The width now reserves the bar; the GUI capture of the fixed form shows
   the area ending exactly on the 20 px margin.
8. **Licensed `4D --headless` prints PDF.** 21.2 (100711) wrote the
   invoice PDF through `OPEN PRINTING JOB` / `Print form` /
   `CLOSE PRINTING JOB` exactly like tool4d — a counter-measurement to the
   4dcli note of 0-byte PDFs from `4D --headless` on 100695.
9. **`LOG EVENT(Into system standard outputs; …; Error message)` goes to
   stderr**, `Information message` to stdout. The suite prints PASS lines
   on stdout and FAIL / ERROR / `RESULT: FAIL` on stderr; the shell gate
   greps both and never trusts the exit code (still `0` on failure).
10. **Coloured buttons need 21 R5.** The original's blue 全選択 /
    請求データ作成 buttons cannot be reproduced on 21.2 (`style custom` +
    `borderStyle custom` colours are 21 R5); banner buttons use
    `style: toolbar` with a white caption instead.
11. **`pgrep -f <scratch path>` matches the agent's own shell** when the
    path appears in the command being run, returning a PID that `ps`
    then calls invalid. Harmless in `run-gui.sh` (the path is not on its
    command line) but confusing in ad-hoc diagnosis.

12. **GUI-only defects** (found by the 4D 21.2 captures, invisible to every
    headless render):
    - `bottomMargin: 0` puts the bottom button row on the window edge: the
      canvas ends at the lowest object, so the margin *is* the gap.
      Generated forms now use 20.
    - A Date held in a plain `Form` property (`Form.useDate`) shows a
      **two-digit year** (`26/12/05`) with `systemShort` and also with
      `systemMedium`, while entity-bound date inputs with the same format
      show `2007/05/25`. The `Form`-bound date inputs use `systemLong`
      (`2026年12月5日 土曜日`) and are 190 px wide.
    - An object-based dropdown with `index` −1 and an empty
      `currentValue` renders as an empty control; the 教材 dropdown now
      sets a placeholder (`教材を選択してください`).
13. **`WINDOW LIST` in a GUI run started with `--skip-onstartup` includes
    the Design Explorer** (`FMP_Tuition - エクスプローラー`, its own
    process). The first smoke run failed its "all windows in one process"
    check on that window, a harness bug; window assertions must exclude it.

## Theming round — dark mode, Liquid Glass, Fluent UI

14. **Colours moved from the forms to CSS classes.** A colour in the form
    JSON always beats the stylesheet, so the generator's `themify()` pass
    replaces every palette colour with a class (`banner`, `onBanner`,
    `panel`, `muted`, `note`, `tile`, `btn`) or `automatic`, drops the
    `colorScheme: "light"` pin and sets `"fluentUI": true`; only the
    printed invoice keeps fixed colours. All gates still pass.
15. **`form-theme` media queries are not evaluated on 4D 21.2 LTS.** A
    `@media (form-theme: mac-classic) { @media (prefers-color-scheme: dark)
    { .btn { stroke: #1A1A1A } } }` rule never applied on 21.2 (100711):
    the captions stayed light. That was fortunate — on 21.2 a regular push
    button draws a **dark face with a light caption** in dark mode, so the
    rule (written from an older note that the face stays white) would have
    made the captions dark-on-dark wherever it did match. It was removed;
    `prefers-color-scheme` rules outside a `form-theme` query do apply on
    21.2.
16. **21 R5 applies Liquid Glass to a project that targets 21.2.** With
    `compatibilityVersion` 2102 unchanged, 4D 21 R5 (100227) on macOS 27
    reported `FORM theme` = `"LiquidGlass"` in every capture and applied
    the `liquid-glass` rules (rounded panels, pill-shaped buttons and 27 px
    dropdowns). The harness reads the theme with
    `Try(Formula from string("FORM theme").call())`, which returns Null on
    21.2 (the command does not exist there) without raising an error.
17. **Dark captures need flattening.** `FORM SCREENSHOT` returns RGBA; in
    dark appearance the page and the native controls are partly
    transparent, so an unflattened capture shows white areas and
    "invisible" inputs that are fine on screen. `run-gui.sh` now composites
    every capture onto the scheme's window colour (4dcli
    `flatten_screenshot.py`).
18. **Sequential GUI launches occasionally vanish.** Even after waiting
    for the previous instance to release the data file (`lsof`), about 1
    launch in 10 exited without running its startup method (no output, no
    error). Every capture and the smoke run now retry once; across 4 runs
    (21.2 / 21 R5 × light / dark) every retry succeeded. Another session's
    4D 21.2 GUI instances (a different project) were running on the same
    desktop at the time; the 4dcli skill records that concurrent GUI
    instances contend for the shared `~/Library/Application Support/4D`
    preferences and caches, the likely cause. They were left alone: the
    harness only ever kills PIDs whose command line holds its own scratch
    path.
19. **Fluent UI is unverified.** The forms opt in and
    `styleSheets_windows.css` has `fluent-ui` rules, but nothing was
    captured on Windows 11.

## Precautions against blocking the desktop

- Every 4D run works on a scratch copy under `$TMPDIR` (outside the
  TCC-guarded `~/Downloads`), with a fresh data file and no journal
  (`journal_file_enabled="false"`: a killed run cannot leave an
  integrate-journal prompt).
- Headless work (suite, render, compile) uses tool4d or `4D --headless`,
  where `CONFIRM`/`ALERT` are refused instead of displayed.
- GUI runs: `open -g -n` (background, new instance), a global
  `ON ERR CALL` that logs errors to `shots/errors.log` + stderr instead of
  a modal, a 4D-side quit guard, a shell deadline, and `kill -9` only of
  PIDs whose command line holds the run's scratch path; a locked console
  is detected up front.
- No synthetic clicks: the smoke test runs each hub tile's exact statement
  in the hub's form context with `CALL FORM`, and the billing flow in the
  利用明細 form context (the `CONFIRM` branch executed directly).

## Source-file limitations (accepted)

- Layouts, scripts and value lists are not extractable; the UI was rebuilt
  from the two official screenshots, the field names and the data.
- The billing files (`請求データ作成履歴.請求データ`, container) are not
  exported by fmptools; the eight seeded runs show their container token,
  and the CSV layout written by `Billing_csv` is a reconstruction.
- The original layouts' portal pop-ups (支払方法 / ステータス per row) are
  replaced by an edit bar that applies to the selected rows.

## Data archaeology

- 22 of the 29 billing references in 利用料金 point at 請求データ rows that
  were deleted before distribution; 4 of those rows are back at 未請求,
  i.e. the author deleted billing data and reset the status by hand.
  1 口座 row points at a deleted student (177). All rows are kept.
- The five surviving 請求データ rows carry the matching stamp
  `2022/12/16 14:27:30`; the 請求データ作成履歴 row of that run was created
  two seconds later (`14:27:32`), which is how the seed links them.
