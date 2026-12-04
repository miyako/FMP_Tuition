//%attributes = {"invisible":true}
// On Load of TuitionRegister (月謝登録)
Form.useDate:=Current date
Form.students:=ds.Students.query("enrolled = true").orderBy("kana asc")
Form.message:=""
Tuition_refresh
