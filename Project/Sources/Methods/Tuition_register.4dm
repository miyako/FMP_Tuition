//%attributes = {"invisible":true}
// 月謝登録 — registers one month's tuition (【月謝】 usage row) for each
// student of $students, on usage date $useDate.
//
// The amount and name come from the student's course (月謝コース), the
// payment method from the student. Students that are not enrolled (在籍),
// have no course, or already have a 【月謝】 row in the same month are
// skipped, so registering twice does not bill twice. The student's
// 最終月謝登録日 is updated and the selection flag (月謝登録_flg) cleared.
//
// Returns {success; created; skipped; message}

#DECLARE($students : cs.StudentsSelection; $useDate : Date) : Object

var $s : cs.StudentsEntity
var $c : cs.ChargesEntity
var $result : Object
var $first; $last : Date
var $stamp : Text
var $nextId : Integer

$result:={success: False; created: 0; skipped: 0; message: ""}
If ($students=Null) || ($useDate=!00-00-00!)
	$result.message:="利用日と生徒を指定してください。"
	return $result
End if

$first:=Add to date($useDate; 0; 0; 1-Day of($useDate))
$last:=Add to date($first; 0; 1; -1)
$stamp:=Stamp_Now
$nextId:=Next_legacyId("Charges")

For each ($s; $students)
	Case of
		: (Not($s.enrolled)) || ($s.course=Null)
			$result.skipped+=1
		: ($s.charges.query("chargeKind = :1 and useDate >= :2 and useDate <= :3"; "【月謝】"; $first; $last).length>0)
			$result.skipped+=1
		Else
			$c:=ds.Charges.new()
			$c.fmId:=Generate UUID
			$c.legacyId:=$nextId
			$nextId+=1
			$c.studentID:=$s.id
			$c.studentFmRef:=$s.legacyId
			$c.useDate:=$useDate
			$c.chargeKind:="【月謝】"
			$c.itemName:=$s.course.name
			$c.amount:=$s.course.monthlyFee
			$c.paymentMethod:=($s.paymentMethod="") ? "未設定" : $s.paymentMethod
			$c.status:="未請求"
			$c.createdAt:=$stamp
			$c.createdBy:=Current user
			$c.modifiedAt:=$stamp
			$c.modifiedBy:=Current user
			$c.save()
			$s.lastTuitionDate:=$useDate
			$result.created+=1
	End case
	If ($s.tuitionFlag) || ($s.lastTuitionDate=$useDate)
		$s.tuitionFlag:=False
		$s.save()
	End if
End for each

$result.success:=($result.created>0)
$result.message:=String($result.created)+" 件の月謝を登録しました。"+(($result.skipped>0) ? "（対象外・登録済み "+String($result.skipped)+" 件）" : "")
return $result
