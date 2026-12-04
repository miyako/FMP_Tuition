//%attributes = {"invisible":true}
// Count line of the 月謝登録 dialog
Form.checkedText:="チェック："+String(Form.students.query("tuitionFlag = true").length)+" / "+String(Form.students.length)+" 名"
Form.students:=Form.students
