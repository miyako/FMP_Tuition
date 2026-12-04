//%attributes = {"invisible":true}
// 教材購入 — registers a material purchase (【教材】 usage row) for a student.
// Amount, name and category come from the material; the payment method from
// the student. Materials that are no longer provided (廃止) are refused.
//
// Returns {success; chargeID; message}

#DECLARE($student : cs.StudentsEntity; $material : cs.MaterialsEntity; $useDate : Date) : Object

var $c : cs.ChargesEntity
var $result; $status : Object
var $stamp : Text

$result:={success: False; chargeID: 0; message: ""}
Case of
	: ($student=Null)
		$result.message:="生徒を選択してください。"
	: ($material=Null)
		$result.message:="教材を選択してください。"
	: ($material.isClosed)
		$result.message:="廃止された教材は登録できません。"
	: ($useDate=!00-00-00!)
		$result.message:="利用日を入力してください。"
	Else
		$stamp:=Stamp_Now
		$c:=ds.Charges.new()
		$c.fmId:=Generate UUID
		$c.legacyId:=Next_legacyId("Charges")
		$c.studentID:=$student.id
		$c.studentFmRef:=$student.legacyId
		$c.materialID:=$material.id
		$c.materialFmRef:=$material.legacyId
		$c.useDate:=$useDate
		$c.chargeKind:="【教材】"
		$c.itemName:=$material.name
		$c.category:=$material.category
		$c.amount:=$material.price
		$c.paymentMethod:=($student.paymentMethod="") ? "未設定" : $student.paymentMethod
		$c.status:="未請求"
		$c.createdAt:=$stamp
		$c.createdBy:=Current user
		$c.modifiedAt:=$stamp
		$c.modifiedBy:=Current user
		$status:=$c.save()
		$result.success:=$status.success
		$result.chargeID:=$c.id
		$result.message:=$status.success ? "教材購入を登録しました。" : "保存できませんでした。"
End case
return $result
