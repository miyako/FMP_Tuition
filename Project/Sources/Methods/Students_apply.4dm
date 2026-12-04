//%attributes = {"invisible":true}
// 生徒 list: applies quick search + dropdown filters. Runs in the Students form.
var $sel : cs.StudentsSelection
var $v : Text

$sel:=ds.Students.all()
If (String(Form.search)#"")
	$v:="@"+Form.search+"@"
	$sel:=$sel.query("name = :1 or kana = :1 or address = :1 or phone = :1 or email = :1"; $v)
End if
$v:=DD_value(Form.ddStatus)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("enrollStatus = :1"; $v)
End if
$v:=DD_value(Form.ddCourse)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("course.name = :1"; $v)
End if
$v:=DD_value(Form.ddPayment)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("paymentMethod = :1"; $v)
End if
Form.students:=$sel.orderBy("kana asc")
Form.countText:=String(Form.students.length)+" / "+String(ds.Students.all().length)+" 名"
