//%attributes = {"invisible":true}
// On Load of Invoice (生徒別請求書; Form.studentID)
var $student : cs.StudentsEntity
$student:=ds.Students.get(Form.studentID)
Form.lines:=Invoice_lines($student)
Form.head:=Invoice_header($student; Form.lines)
Form.message:=(Form.lines.length=0) ? "未請求・未入金の明細はありません。" : ""
