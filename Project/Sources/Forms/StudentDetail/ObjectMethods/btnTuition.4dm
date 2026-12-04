// 月謝登録 — this student, today
var $r : Object
If (Not(StudentDetail_save))
	return
End if
$r:=Tuition_register(ds.Students.query("id = :1"; Form.student.id); Current date)
Form.message:=$r.message
StudentDetail_refresh
