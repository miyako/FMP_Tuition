//%attributes = {"invisible":true}
// 保存 of StudentDetail. Returns False (with Form.message) when not saved.
#DECLARE() : Boolean

var $s : cs.StudentsEntity
var $acc : cs.BankAccountsEntity
var $status : Object
var $course : Text
var $stamp : Text

$s:=Form.student
If (Trim($s.name)="")
	Form.message:="生徒氏名を入力してください。"
	return False
End if
$stamp:=Stamp_Now
$course:=DD_value(Form.ddCourse)
$s.courseID:=($course="") ? 0 : Num(ds.Courses.query("name = :1"; $course).first().id)
$s.courseFmRef:=($s.course=Null) ? 0 : $s.course.legacyId
$s.paymentMethod:=DD_value(Form.ddPayment)
$s.enrollStatus:=DD_value(Form.ddStatus)
$s.enrolled:=($s.enrollStatus="在籍")
If ($s.enrollStatus="退会") && ($s.leaveDate=!00-00-00!)
	$s.leaveDate:=Current date
End if
If ($s.isNew())
	$s.fmId:=Generate UUID
	$s.legacyId:=Next_legacyId("Students")
	$s.createdAt:=$stamp
	$s.createdBy:=Current user
End if
$s.modifiedAt:=$stamp
$s.modifiedBy:=Current user
$status:=$s.save()
If (Not($status.success))
	Form.message:="保存できませんでした："+String($status.statusText)
	return False
End if

$acc:=Form.account
$acc.accountType:=DD_value(Form.ddAcctType)
If ($acc.isNew()) && ($acc.bankName="") && ($acc.accountNumber="") && ($acc.accountHolder="")
	// no account entered: nothing to store
Else
	If ($acc.isNew())
		$acc.fmId:=Generate UUID
		$acc.legacyId:=Next_legacyId("BankAccounts")
		$acc.createdAt:=$stamp
		$acc.createdBy:=Current user
	End if
	$acc.studentID:=$s.id
	$acc.studentFmRef:=$s.legacyId
	$acc.modifiedAt:=$stamp
	$acc.modifiedBy:=Current user
	$acc.save()
End if
Form.message:="保存しました。"
StudentDetail_refresh
return True
