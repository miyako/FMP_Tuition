//%attributes = {"invisible":true}
// Headless acceptance suite (tool4d or 4D --headless), run by dev/run-tests.sh
// against a fresh data file. Prints PASS/FAIL lines and a final
// "RESULT: PASS|FAIL" marker; the exit code alone proves nothing (4dcli).

var $t; $r; $sum; $o : Object
var $s : cs.StudentsEntity
var $c : cs.ChargesEntity
var $b : cs.BillingsEntity
var $batch : cs.BillingBatchesEntity
var $sel : cs.ChargesSelection
var $shift; $n; $before : Integer
var $d : Date
var $csv; $name : Text
var $forms : Collection
var $pdf : 4D.File

ON ERR CALL("dump_on_err"; ek local)
$t:={pass: 0; fail: 0; failed: []}

// --- seed ---------------------------------------------------------------
T_check($t; "seed runs on an empty database"; SeedData(True); "SeedData returned False")
T_check($t; "seed is idempotent"; Not(SeedData(True)); "second SeedData seeded again")

$o:={courses: ds.Courses.all().length; materials: ds.Materials.all().length; students: ds.Students.all().length; \
	accounts: ds.BankAccounts.all().length; charges: ds.Charges.all().length; billings: ds.Billings.all().length; \
	batches: ds.BillingBatches.all().length}
T_check($t; "row counts match the fmp12 dump"; JSON Stringify($o)=JSON Stringify({courses: 10; materials: 10; students: 52; accounts: 29; charges: 51; billings: 5; batches: 8}); JSON Stringify($o))

$s:=ds.Students.query("name = :1"; "山岸剛").first()
T_check($t; "FileMaker UUID and serial kept verbatim"; ($s#Null) && ($s.fmId="98C73AA1-1361-924D-B538-2E1866E6E60E") && ($s.legacyId=127); ($s=Null) ? "山岸剛 not found" : $s.fmId)
T_check($t; "student -> course relation"; ($s#Null) && ($s.course#Null) && ($s.course.name="中学生コース") && ($s.course.monthlyFee=10000); "course of 山岸剛")
T_check($t; "every student resolves its course"; ds.Students.query("courseID = 0").length=0; String(ds.Students.query("courseID = 0").length))
T_check($t; "FileMaker PUA characters stripped"; ds.BillingBatches.query("containerToken = :1"; "02").length=1; "containerToken 02")

// --- counts of the original 利用明細 screenshot --------------------------
$sum:=Charges_summary(ds.Charges.all())
T_check($t; "summary counts equal the original screenshot"; $sum.text="合計：51件 ( 未設定：4件　現金支払：15件　口座振込：32件 / 未請求：26件　未入金：25件　入金済：0件　NG：0件 )"; $sum.text)

// --- foreign keys and orphans --------------------------------------------
T_check($t; "every charge resolves its student"; ds.Charges.query("studentID = 0").length=0; String(ds.Charges.query("studentID = 0").length))
T_check($t; "material charges resolve their material"; ds.Charges.query("chargeKind = :1 and materialID = 0"; "【教材】").length=0; "unresolved materials")
T_check($t; "7 charges link to surviving billing data"; ds.Charges.query("billingID > 0").length=7; String(ds.Charges.query("billingID > 0").length))
T_check($t; "22 orphan billing references keep their token"; ds.Charges.query("billingID = 0 and billingFmRef > 0").length=22; String(ds.Charges.query("billingID = 0 and billingFmRef > 0").length))
T_check($t; "1 orphan bank account (student 177 deleted)"; ds.BankAccounts.query("studentID = 0 and studentFmRef = 177").length=1; "orphan account")

$b:=ds.Billings.query("legacyId = 198").first()
T_check($t; "billing 198 = sum of its charges (10,000 + 5,000)"; ($b#Null) && ($b.amount=15000) && (Num($b.charges.sum("amount"))=15000) && ($b.charges.length=2); "billing 198")
T_check($t; "seeded billings linked to their history run"; ds.Billings.query("batchID = 0").length=0; String(ds.Billings.query("batchID = 0").length)+" unlinked")
$batch:=($b=Null) ? Null : $b.batch
T_check($t; "history run totals recomputed"; ($batch#Null) && ($batch.recordCount=5) && ($batch.totalAmount=55000); ($batch=Null) ? "no batch" : String($batch.recordCount)+"/"+String($batch.totalAmount))

// --- date shift ----------------------------------------------------------
$shift:=((Year of(Current date)*12)+Month of(Current date)-1)-((2022*12)+12)
$c:=ds.Charges.query("legacyId = 308").first()
T_check($t; "usage dates shifted by whole months"; ($c#Null) && ($c.useDate=Add to date(!2022-11-15!; 0; $shift; 0)); ($c=Null) ? "charge 308 missing" : String($c.useDate))
$d:=ds.Charges.all().max("useDate")
T_check($t; "newest usage date is in last month"; Month of($d)=Month of(Add to date(Current date; 0; -1; 0)); String($d))
T_check($t; "birth dates are not shifted"; ($s#Null) && ($s.birthDate=!2007-05-25!); ($s=Null) ? "" : String($s.birthDate))

// --- 請求データ作成 --------------------------------------------------------
$sel:=ds.Charges.query("legacyId in :1"; [314; 317; 318; 319])  // 未入金, 未設定, 現金 4000, 現金 6000
$before:=ds.BillingBatches.all().length
$r:=Billing_create($sel; Current date)
T_check($t; "billing data created per student and payment method"; $r.success && ($r.billings=1) && ($r.charges=2) && ($r.skipped=2); JSON Stringify($r))
$c:=ds.Charges.query("legacyId = 318").first()
T_check($t; "billed rows become 未入金 with today's 請求データ作成日"; ($c.status="未入金") && ($c.billedDate=Current date) && ($c.billing#Null) && ($c.billing.amount=10000); $c.status+" "+String($c.billedDate))
T_check($t; "未設定 row is left 未請求"; ds.Charges.query("legacyId = 317").first().status="未請求"; "row 317")
$batch:=ds.BillingBatches.get($r.batchID)
T_check($t; "history run recorded with its CSV file"; (ds.BillingBatches.all().length=($before+1)) && ($batch#Null) && ($batch.recordCount=1) && ($batch.totalAmount=10000); "batch")
$csv:=($batch=Null) ? "" : $batch.csvText
T_check($t; "CSV has a header and one billing line"; (Split string($csv; Char(Carriage return)+Char(Line feed); sk ignore empty strings).length=2) && (Position("請求データ管理ID"; $csv)=1) && (Position(",現金,10000,"; $csv)>0); $csv)
$r:=Billing_create(ds.Charges.query("legacyId = 317"); Current date)
T_check($t; "nothing billable -> no billing data"; Not($r.success) && ($r.billings=0); JSON Stringify($r))
T_check($t; "CSV quoting"; Billing_csvLine(["a,b"; "c\"d"; "e"])="\"a,b\",\"c\"\"d\",e"; Billing_csvLine(["a,b"; "c\"d"; "e"]))

// --- 月謝登録 --------------------------------------------------------------
$n:=ds.Students.query("enrolled = true and courseID > 0").length
$r:=Tuition_register(ds.Students.all(); Current date)
T_check($t; "tuition registered for every enrolled student"; $r.created=$n; JSON Stringify($r)+" expected "+String($n))
$c:=ds.Charges.query("studentID = :1 and chargeKind = :2 and useDate = :3"; $s.id; "【月謝】"; Current date).first()
T_check($t; "tuition amount and name come from the course"; ($c#Null) && ($c.amount=10000) && ($c.itemName="中学生コース") && ($c.status="未請求"); "charge of 山岸剛")
T_check($t; "最終月謝登録日 updated"; ds.Students.get($s.id).lastTuitionDate=Current date; String(ds.Students.get($s.id).lastTuitionDate))
$r:=Tuition_register(ds.Students.all(); Current date)
T_check($t; "registering the same month twice bills nothing"; $r.created=0; JSON Stringify($r))

// --- 教材購入 --------------------------------------------------------------
$r:=Material_purchase($s; ds.Materials.query("legacyId = 56").first(); Current date)
$c:=ds.Charges.get($r.chargeID)
T_check($t; "material purchase registered"; $r.success && ($c#Null) && ($c.amount=5000) && ($c.category="中学生コース") && ($c.chargeKind="【教材】"); JSON Stringify($r))
$r:=Material_purchase($s; ds.Materials.query("legacyId = 51").first(); Current date)
T_check($t; "closed material refused"; Not($r.success); JSON Stringify($r))

// --- portal edits ----------------------------------------------------------
$c:=ds.Charges.query("legacyId = 308").first()
$n:=Charges_applyEdit(ds.Charges.query("legacyId = 308"); {status: "入金済"})
T_check($t; "入金済 stamps today's 入金日"; ($n=1) && (ds.Charges.get($c.id).paidDate=Current date) && (ds.Charges.get($c.id).status="入金済"); String($n))

// --- invoice PDF -----------------------------------------------------------
$s:=ds.Students.query("legacyId = 129").first()
Folder(fk database folder).folder("output").create()
$pdf:=Folder(fk database folder).folder("output").file("invoice_129.pdf")
$r:=Invoice_print($s; $pdf.path)
T_check($t; "invoice lines = unsettled rows of the student"; ($r.lines=Invoice_lines($s).length) && ($r.lines>0); JSON Stringify($r))
T_check($t; "invoice PDF written"; $pdf.exists && ($pdf.size>2000); String($pdf.size)+" bytes")

// --- Null safety (catalog never_null) ---------------------------------------
$o:=ds.Charges.new()
T_check($t; "new entity text/number/bool attributes are blank, not Null"; (Value type($o.category)=Is text) && (Value type($o.amount)#Is null) && (Value type($o.billingFlag)=Is boolean); String(Value type($o.category))+"/"+String(Value type($o.amount))+"/"+String(Value type($o.billingFlag)))
$batch:=ds.BillingBatches.query("containerToken = :1"; "02").first()
T_check($t; "seeded history row labels its FileMaker container"; ($batch#Null) && (Position("コンテナ 02"; $batch.fileLabel)>0); ($batch=Null) ? "" : $batch.fileLabel)

// --- every form loads ------------------------------------------------------
$forms:=Folder("/PACKAGE/Project/Sources/Forms").folders().extract("name")
For each ($name; $forms)
	ARRAY TEXT($objects; 0)
	ARRAY POINTER($vars; 0)
	FORM LOAD($name)
	FORM GET OBJECTS($objects; $vars)
	FORM UNLOAD
	T_check($t; "form loads: "+$name; Size of array($objects)>1; String(Size of array($objects))+" objects")
End for each

LOG EVENT(Into system standard outputs; "RESULT: "+(($t.fail=0) ? "PASS" : "FAIL")+" "+String($t.pass)+" passed, "+String($t.fail)+" failed"+Char(Line feed); ($t.fail=0) ? Information message : Error message)
QUIT 4D
