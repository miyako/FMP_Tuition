//%attributes = {"invisible":true}
// Student selected in the 教材購入 dialog (or Null)
#DECLARE() : cs.StudentsEntity
If (Num(Form.ddStudent.index)<0)
	return Null
End if
return ds.Students.get(Form.studentIds[Form.ddStudent.index])
