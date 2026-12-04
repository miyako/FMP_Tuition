//%attributes = {"invisible":true}
// Seeds the database from Resources/sampleData.json, generated from the
// original 月謝管理.fmp12 with fmp2json (dev/make_sample_data.py; mapping in
// Documentation/Port-mapping.md). Runs only when the database is empty.
//
// * The original FileMaker UUID 主キー is kept verbatim in fmId and the
//   numeric kp_*管理ID in legacyId; 4D longint ids come from autosequence and
//   foreign keys are resolved through legacyId maps.
// * A foreign key that points at a deleted parent (orphan: 22 charges point
//   at deleted 請求データ, 1 account at a deleted student) keeps its token in
//   *FmRef and gets 0, i.e. a Null relation — the blank related field
//   FileMaker shows.
// * Business dates are shifted by whole months so that the newest usage
//   month of the sample (2022/12) becomes last month (Seed_monthShift);
//   birth dates and audit timestamps stay verbatim.

#DECLARE($silent : Boolean) : Boolean

var $data; $row; $e; $ids : Object
var $file : 4D.File
var $rows : Collection
var $shift : Integer

If (ds.Students.all().length>0)
	If (Not($silent))
		ALERT("サンプルデータは既に登録されています。")
	End if
	return False
End if

$file:=File("/RESOURCES/sampleData.json")
If (Not($file.exists))
	If (Not($silent))
		ALERT("sampleData.json が見つかりません。")
	End if
	return False
End if

$data:=JSON Parse($file.getText())
$shift:=Seed_monthShift($data.charges)

// --- parents without foreign keys
ds.Courses.fromCollection($data.courses)
ds.Materials.fromCollection($data.materials)

// legacyId -> id maps
$ids:={courses: {}; materials: {}; students: {}; billings: {}; batches: {}}
For each ($e; ds.Courses.all())
	$ids.courses[String($e.legacyId)]:=$e.id
End for each
For each ($e; ds.Materials.all())
	$ids.materials[String($e.legacyId)]:=$e.id
End for each

// --- students
$rows:=[]
For each ($row; $data.students)
	$rows.push({fmId: $row.fmId; legacyId: $row.legacyId; name: $row.name; kana: $row.kana; \
		birthDate: Seed_date($row.birthDate; 0); postalCode: $row.postalCode; address: $row.address; \
		phone: $row.phone; email: $row.email; joinDate: Seed_date($row.joinDate; $shift); \
		leaveDate: Seed_date($row.leaveDate; $shift); enrolled: $row.enrolled; \
		enrollStatus: $row.enrollStatus; paymentMethod: $row.paymentMethod; \
		courseID: Num($ids.courses[String($row.courseLegacyId)]); courseFmRef: $row.courseLegacyId; \
		lastTuitionDate: Seed_date($row.lastTuitionDate; $shift); tuitionFlag: $row.tuitionFlag; \
		createdAt: $row.createdAt; createdBy: $row.createdBy; modifiedAt: $row.modifiedAt; modifiedBy: $row.modifiedBy})
End for each
ds.Students.fromCollection($rows)
For each ($e; ds.Students.all())
	$ids.students[String($e.legacyId)]:=$e.id
End for each

// --- bank accounts
$rows:=[]
For each ($row; $data.accounts)
	$rows.push({fmId: $row.fmId; legacyId: $row.legacyId; \
		studentID: Num($ids.students[String($row.studentLegacyId)]); studentFmRef: $row.studentLegacyId; \
		bankName: $row.bankName; bankCode: $row.bankCode; branchName: $row.branchName; \
		branchCode: $row.branchCode; accountType: $row.accountType; accountNumber: $row.accountNumber; \
		accountHolder: $row.accountHolder; \
		createdAt: $row.createdAt; createdBy: $row.createdBy; modifiedAt: $row.modifiedAt; modifiedBy: $row.modifiedBy})
End for each
ds.BankAccounts.fromCollection($rows)

// --- billing history (the generated files are container data: not exported)
$rows:=[]
For each ($row; $data.batches)
	$rows.push({fmId: $row.fmId; containerToken: $row.containerToken; fileName: ""; csvText: ""; \
		recordCount: 0; totalAmount: 0; \
		createdAt: Seed_stamp($row.createdAt; $shift); createdBy: $row.createdBy; \
		modifiedAt: $row.modifiedAt; modifiedBy: $row.modifiedBy})
End for each
ds.BillingBatches.fromCollection($rows)

// --- billing data (batchID: matched on the creation stamp, see Seed_linkBatches)
$rows:=[]
For each ($row; $data.billings)
	$rows.push({fmId: $row.fmId; legacyId: $row.legacyId; \
		studentID: Num($ids.students[String($row.studentLegacyId)]); studentFmRef: $row.studentLegacyId; \
		batchID: 0; amount: $row.amount; batchStamp: Seed_stamp($row.batchStamp; $shift); \
		paymentMethod: $row.paymentMethod; status: $row.status; fileDate: Seed_date($row.fileDate; $shift); \
		createdAt: $row.createdAt; createdBy: $row.createdBy; modifiedAt: $row.modifiedAt; modifiedBy: $row.modifiedBy})
End for each
ds.Billings.fromCollection($rows)
For each ($e; ds.Billings.all())
	$ids.billings[String($e.legacyId)]:=$e.id
End for each
Seed_linkBatches()

// --- usage charges (利用料金)
$rows:=[]
For each ($row; $data.charges)
	$rows.push({fmId: $row.fmId; legacyId: $row.legacyId; \
		studentID: Num($ids.students[String($row.studentLegacyId)]); studentFmRef: $row.studentLegacyId; \
		materialID: Num($ids.materials[String($row.materialLegacyId)]); materialFmRef: $row.materialLegacyId; \
		billingID: Num($ids.billings[String($row.billingLegacyId)]); billingFmRef: $row.billingLegacyId; \
		useDate: Seed_date($row.useDate; $shift); chargeKind: $row.chargeKind; itemName: $row.itemName; \
		category: $row.category; amount: $row.amount; paymentMethod: $row.paymentMethod; status: $row.status; \
		paidDate: Seed_date($row.paidDate; $shift); billedDate: Seed_date($row.billedDate; $shift); \
		billingFlag: $row.billingFlag; \
		createdAt: $row.createdAt; createdBy: $row.createdBy; modifiedAt: $row.modifiedAt; modifiedBy: $row.modifiedBy})
End for each
ds.Charges.fromCollection($rows)

If (Not($silent))
	ALERT("サンプルデータを登録しました。")
End if
return True
