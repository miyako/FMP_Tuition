//%attributes = {"invisible":true}
// Form data of the invoice header/footer (screen preview and print)
#DECLARE($student : cs.StudentsEntity; $lines : cs.ChargesSelection) : Object

var $head : Object

$head:={issueDate: String(Current date; "yyyy年M月d日"); studentName: ""; kana: ""; postal: ""; address: ""; \
	courseName: ""; paymentMethod: ""; total: 0; totalText: ""; count: 0; school: "月謝管理"}
If ($student#Null)
	$head.studentName:=$student.name+" 様"
	$head.kana:=$student.kana
	$head.postal:=($student.postalCode="") ? "" : "〒"+$student.postalCode
	$head.address:=$student.address
	$head.courseName:=($student.course=Null) ? "" : $student.course.name
	$head.paymentMethod:=$student.paymentMethod
End if
If ($lines#Null)
	$head.total:=Num($lines.sum("amount"))
	$head.count:=$lines.length
End if
$head.totalText:=String($head.total; "###,###,##0")+" 円（税込）"
return $head
