//%attributes = {"invisible":true}
// Lines of the per-student invoice (生徒別請求書): the student's usage rows
// that are not settled yet (未請求 / 未入金), oldest first
#DECLARE($student : cs.StudentsEntity) : cs.ChargesSelection

If ($student=Null)
	return ds.Charges.newSelection()
End if
return $student.charges.query("status = :1 or status = :2"; "未請求"; "未入金").orderBy("useDate asc, legacyId asc")
