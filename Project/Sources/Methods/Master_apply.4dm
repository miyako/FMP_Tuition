//%attributes = {"invisible":true}
// Courses / Materials list (Form.dataClass)
var $name : Text
$name:=Form.dataClass
Form.items:=ds[$name].all().orderBy("isClosed asc, legacyId asc")
Form.countText:=String(Form.items.length)+" 件（提供中 "+String(Form.items.query("isClosed = false").length)+" 件）"
If (Form.edit=Null)
	Master_edit(Null)
End if
