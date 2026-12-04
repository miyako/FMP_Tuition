// 登録
var $r : Object
var $checked : cs.StudentsSelection
$checked:=Form.students.query("tuitionFlag = true")
If ($checked.length=0)
	Form.message:="月謝を登録する生徒をチェックしてください。"
	return
End if
$r:=Tuition_register($checked; Form.useDate)
Form.message:=$r.message
If ($r.success)
	ALERT($r.message)
	ACCEPT
Else
	Tuition_refresh
End if
