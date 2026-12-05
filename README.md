# FMP_Tuition — 月謝管理 (Tuition Management)

A 4D 21.2 port of the Claris FileMaker sample app **0118 月謝管理**
(<https://content.claris.com/jpapps/0118>), built with the
[miyako/skills](https://github.com/miyako/skills) skillset.

The original application manages the monthly tuition (月謝) and teaching
material fees (教材料金) of a school's students: it registers students,
courses and materials, records usage (利用明細: one month's tuition or a
material purchase), and creates **billing data** (請求データ) per student
and payment method for a collection agency (収納代行業者), keeping a history
of every billing run.

![Hub](Documentation/screenshots/gui_Home.png)

## Running

Open `Project/FMP_Tuition.4DProject` with 4D 21.2 or later. On first start
the empty database is seeded from `Resources/sampleData.json`, which was
extracted from the original `月謝管理.fmp12` (all 165 records, original
FileMaker keys kept for provenance). The sample's dates are moved forward
by whole months so that its newest usage month is last month; the current
month is free for 月謝登録. The UI and the data are Japanese.

## Screens

| Form | Original layout | Purpose |
|---|---|---|
| `Home` | ホーム | hub: 生徒 / コース/月謝 / 教材 / 利用明細 / 請求データ作成履歴, このファイルについて, 閉じる |
| `Students`, `StudentDetail` | 生徒 | student list (quick search, 在籍状況 / コース / 支払方法 filters) and detail with bank account (口座), usage rows, 月謝登録 / 教材購入 / 請求書 |
| `Courses` | コース/月謝 | monthly courses and fees; 提供状況 (提供中 / 廃止) |
| `Materials` | 教材 | teaching materials per course and their price |
| `Charges` | 利用明細 | usage ledger: count line as on the original (合計 / 未設定 / 現金支払 / 口座振込 / 未請求 / 未入金 / 入金済 / NG), filters, データ作成 checkboxes, 全選択, edit bar for 支払方法 / ステータス / 入金日, **請求データ作成** |
| `TuitionRegister` | 月謝登録 | registers one month's tuition for the checked enrolled students (fee from the course, payment method from the student; a month is never billed twice) |
| `MaterialPurchase` | 教材購入 | registers a material purchase for a student |
| `Batches` | 請求データ作成履歴 | billing runs, their 請求データ rows and the generated CSV file |
| `Invoice`, `InvoicePrint` | 生徒別請求書 | per-student invoice of the unsettled rows, saved as PDF |
| `About` | このファイルについて | credits |

The 請求データ作成 rule: only rows with ステータス 未請求 and a payment method
(現金 / 口座振込) are billed; they are grouped per student and payment
method into one 請求データ row with the sum, become 未入金 with today's
請求データ作成日, and the run is stored in 請求データ作成履歴 with its CSV.

| 利用明細 | 生徒 |
|---|---|
| ![Charges](Documentation/screenshots/gui_Charges.png) | ![Student](Documentation/screenshots/gui_StudentDetail.png) |
| **月謝登録** | **生徒別請求書 (PDF)** |
| ![Tuition](Documentation/screenshots/gui_TuitionRegister.png) | ![Invoice PDF](Documentation/screenshots/invoice_pdf.png) |

`Documentation/screenshots/gui_*` are runtime captures from 4D 21.2
(`dev/run-gui.sh`: each form opened with `DIALOG` on the seeded data,
captured from inside the form). `static_*` and `loaded_*` come from the
headless gate (`dev/run-tests.sh`): the static templates, and the forms
after their real On Load code ran with no window (list-box rows and button
captions are not drawn by that renderer; see FINDINGS.md, item 6).

## Appearance: dark mode, Liquid Glass, Fluent UI

The forms carry CSS classes instead of colours; the palette lives in
`Project/Sources/styleSheets.css` (light / dark), the theme rules in
`styleSheets_mac.css` (Liquid Glass) and `styleSheets_windows.css`
(Fluent UI). Push buttons are 28–32 px and dropdowns 27 px, so Liquid Glass
draws them all with its rounded chrome; the tile icons have `_dark` variants.

| | Light | Dark |
|---|---|---|
| **4D 21.2** (classic) | ![](Documentation/screenshots/themes/21.2-light_StudentDetail.png) | ![](Documentation/screenshots/themes/21.2-dark_StudentDetail.png) |
| **4D 21 R5, macOS 27** (Liquid Glass) | ![](Documentation/screenshots/themes/21R5-light_Charges.png) | ![](Documentation/screenshots/themes/21R5-dark_Home.png) |

* **Dark mode** — verified on 4D 21.2 and 21 R5 (runtime captures of every
  form in both schemes, `SCHEME=dark dev/run-gui.sh`).
* **Liquid Glass** — verified on 4D 21 R5 (100227) on macOS 27: the project
  keeps its 21.2 target and 21 R5 applies Liquid Glass to it (`FORM theme`
  = `LiquidGlass` logged in every capture). On 4D 21.2 the `liquid-glass`
  rules simply never match.
* **Fluent UI** — every screen form opts in (`"fluentUI": true`) and
  `styleSheets_windows.css` has `fluent-ui` rules, but this is **unverified**:
  it needs Windows 11 with 4D 21 R2 or later and was never captured there.

## Structure

- Business logic lives in project methods that the forms call and the
  tests call directly: `Billing_create` (請求データ作成), `Billing_csv`,
  `Tuition_register` (月謝登録), `Material_purchase` (教材購入),
  `Charges_applyEdit`, `Charges_summary`, `Invoice_print`.
- Seeding: `SeedData` (+ `Seed_*`), run by `Start` before the
  `CALL WORKER(1)` hop so it also works under tool4d.
- Windows: `Start` (hub, 4dstartup pattern), `OpenWindow` (non-blocking
  lists, reused by title), `OpenModal` (detail dialogs in a window sized to
  the form).
- Forms are generated by `dev/make_forms.py`; object methods are
  hand-written. The catalog is generated by `dev/make_catalog.py`, the
  sample data by `dev/make_sample_data.py` from the fmp2json dump.

## Testing

```sh
dev/run-tests.sh               # static gates + tool4d suite + headless render + compile
ENGINE=4d dev/run-tests.sh     # the suite under licensed 4D --headless instead
dev/run-gui.sh                 # 4D GUI: runtime capture of every form + smoke test of the real path
                               # (skips with rc 2 when the console is locked)
SCHEME=dark dev/run-gui.sh     # the same in dark mode (captures flattened onto the window colour)
APP="/Applications/4D 21 R5 (100227)/4D.app" \
TOOL4D="/Applications/4D 21 R5 (100227)/tool4d.app/Contents/MacOS/tool4d" \
  dev/run-gui.sh               # Liquid Glass (4D 21 R3+ on macOS 26+)
```

`dev/run-tests.sh` ends with `RESULT: PASS` when every gate passes: catalog
DTD and UUIDs, form schema / wiring / documented rules / audit / overlaps,
`DIALOG(` only in the window helpers, no token suffixes, LSP check-syntax,
the 49-assertion headless suite (`test_all`), a headless render of every
form running its real On Load code, and `Compile project`. The GUI harness
(`dev/gui/`, copied only into scratch copies) never leaves a dialog on the
desktop; see FINDINGS.md, "Precautions".

The tools under `tools/` are provisioned per the skillset's `4dtools`
skill and are not committed.

## Documentation

- `Documentation/Port-mapping.md` — table/field mapping FileMaker → 4D, what
  was not ported, data decisions
- `FINDINGS.md` — chokepoints, failures and findings of the port

## Credits

Original application 「月謝管理」 by 株式会社Pepo, distributed by Claris
International Inc. as FileMaker sample app 0118. This repository ports it
to 4D for demonstration purposes; it is not affiliated with or endorsed by
the original author or Claris. The original `.fmp12` file is not
redistributed here.
