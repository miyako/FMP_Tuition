//%attributes = {"invisible":true}
// Opens the student detail as a modal dialog; Null opens a new student
#DECLARE($student : cs.StudentsEntity)

var $data : Object

If ($student=Null)
	$student:=ds.Students.new()
	$student.enrolled:=True
	$student.enrollStatus:="在籍"
	$student.paymentMethod:="未設定"
	$student.joinDate:=Current date
End if
$data:={student: $student}
OpenModal("StudentDetail"; ($student.isNew()) ? "生徒の新規登録" : "生徒 "+$student.name; $data)
