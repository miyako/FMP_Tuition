//%attributes = {"invisible":true}
// 請求データ作成 — creates billing data from the checked usage rows.
//
// Only rows whose ステータス is 未請求 and whose 支払方法 is set (現金 /
// 口座振込) are billed; the others are reported as skipped (the original
// layout says: "ステータスが未請求の場合、請求データを作成できます。支払方法を
// 設定してください。"). Billed rows are grouped per student and payment
// method: one 請求データ row per group with the sum as 請求金額 (the seeded
// sample shows this rule: 198 = 10,000 + 5,000 for student 127 / 口座振込).
// Every billed row gets status 未入金, its 請求データ作成日 and the link to the
// billing row, and the run is recorded in 請求データ作成履歴 together with the
// generated CSV file (Billing_csv).
//
// Returns {success; billings; charges; skipped; batchID; message}

#DECLARE($charges : cs.ChargesSelection; $when : Date) : Object

var $eligible; $group : cs.ChargesSelection
var $batch : cs.BillingBatchesEntity
var $billing : cs.BillingsEntity
var $c : cs.ChargesEntity
var $result; $groups; $status : Object
var $key; $stamp : Text
var $keys : Collection
var $nextId : Integer

$result:={success: False; billings: 0; charges: 0; skipped: 0; batchID: 0; message: ""}

If ($charges=Null)
	$result.message:="明細が選択されていません。"
	return $result
End if

$eligible:=$charges.query("status = :1 and (paymentMethod = :2 or paymentMethod = :3)"; "未請求"; "現金"; "口座振込")
$result.skipped:=$charges.length-$eligible.length

If ($eligible.length=0)
	$result.message:="請求データを作成できる明細がありません（ステータスが未請求で、支払方法が設定されている明細のみ作成できます）。"
	return $result
End if

// group per student + payment method
$groups:={}
$keys:=[]
For each ($c; $eligible.orderBy("studentID asc, paymentMethod asc, useDate asc"))
	$key:=String($c.studentID)+"|"+$c.paymentMethod
	If ($groups[$key]=Null)
		$groups[$key]:=ds.Charges.newSelection()
		$keys.push($key)
	End if
	$groups[$key].add($c)
End for each

$stamp:=String($when; "yyyy/MM/dd")+" "+String(Current time; HH MM SS)

ds.startTransaction()

$batch:=ds.BillingBatches.new()
$batch.fmId:=Generate UUID
$batch.createdAt:=$stamp
$batch.createdBy:=Current user
$batch.modifiedAt:=$stamp
$batch.modifiedBy:=Current user
$batch.fileName:="請求データ_"+String($when; "yyyyMMdd")+"_"+Replace string(String(Current time; HH MM SS); ":"; "")+".csv"
$status:=$batch.save()
If (Not($status.success))
	ds.cancelTransaction()
	$result.message:="請求データ作成履歴を保存できませんでした。"
	return $result
End if

$nextId:=Next_legacyId("Billings")
For each ($key; $keys)
	$group:=$groups[$key]
	$billing:=ds.Billings.new()
	$billing.fmId:=Generate UUID
	$billing.legacyId:=$nextId
	$nextId+=1
	$billing.studentID:=$group.first().studentID
	$billing.studentFmRef:=Num($group.first().student.legacyId)
	$billing.batchID:=$batch.id
	$billing.amount:=Num($group.sum("amount"))
	$billing.batchStamp:=$stamp
	$billing.paymentMethod:=$group.first().paymentMethod
	$billing.status:="未請求"
	$billing.fileDate:=$when
	$billing.createdAt:=$stamp
	$billing.createdBy:=Current user
	$billing.modifiedAt:=$stamp
	$billing.modifiedBy:=Current user
	$status:=$billing.save()
	If (Not($status.success))
		ds.cancelTransaction()
		$result.message:="請求データを保存できませんでした。"
		return $result
	End if
	For each ($c; $group)
		$c.billingID:=$billing.id
		$c.billingFmRef:=$billing.legacyId
		$c.status:="未入金"
		$c.billedDate:=$when
		$c.billingFlag:=False
		$c.modifiedAt:=$stamp
		$c.modifiedBy:=Current user
		$status:=$c.save()
		If (Not($status.success))
			ds.cancelTransaction()
			$result.message:="明細を更新できませんでした（他のユーザーが編集中の可能性があります）。"
			return $result
		End if
	End for each
	$result.billings+=1
End for each

$batch.recordCount:=$result.billings
$batch.totalAmount:=Num($eligible.sum("amount"))
$batch.csvText:=Billing_csv($batch)
$batch.save()

ds.validateTransaction()

$result.success:=True
$result.charges:=$eligible.length
$result.batchID:=$batch.id
$result.message:=String($result.billings)+" 件の請求データを作成しました（明細 "+String($result.charges)+" 件"+(($result.skipped>0) ? "、対象外 "+String($result.skipped)+" 件" : "")+"）。"
return $result
