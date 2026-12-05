//%attributes = {"invisible":true}
// On Load of the 教材購入 dialog (Form.studentID preselects the student)
var $students : cs.StudentsSelection
var $s : cs.StudentsEntity
var $m : cs.MaterialsEntity
var $labels : Collection

$students:=ds.Students.query("enrolled = true").orderBy("kana asc")
Form.studentIds:=$students.id
$labels:=[]
For each ($s; $students)
	$labels.push($s.name+"（"+$s.kana+"）")
End for each
Form.ddStudent:=DD_make($labels; Null)
Form.ddStudent.index:=Form.studentIds.indexOf(Num(Form.studentID))
Form.materialIds:=ds.Materials.query("isClosed = false").orderBy("legacyId asc").id
$labels:=[]
For each ($m; ds.Materials.query("isClosed = false").orderBy("legacyId asc"))
	$labels.push($m.name+"　"+String($m.price; "###,##0")+" 円")
End for each
Form.ddMaterial:=DD_make($labels; Null)
Form.ddMaterial.currentValue:="教材を選択してください"  // shown while index is -1
Form.useDate:=Current date
Form.message:=""
MaterialPurchase_info
