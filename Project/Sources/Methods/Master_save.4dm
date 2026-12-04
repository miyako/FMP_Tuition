//%attributes = {"invisible":true}
// 保存 of the Courses / Materials editor
var $e : 4D.Entity
var $status : Object
var $stamp : Text

$e:=Form.edit
If ($e=Null)
	return
End if
If (Trim($e.name)="")
	Form.message:="名称を入力してください。"
	return
End if
$stamp:=Stamp_Now
$e.availability:=DD_value(Form.ddAvail)
$e.isClosed:=($e.availability="廃止")
If ($e.isNew())
	$e.fmId:=Generate UUID
	$e.legacyId:=Next_legacyId(Form.dataClass)
	$e.createdAt:=$stamp
	$e.createdBy:=Current user
End if
$e.modifiedAt:=$stamp
$e.modifiedBy:=Current user
$status:=$e.save()
If ($status.success)
	Master_apply
	Master_edit($e)
	Form.message:="保存しました。"
Else
	Form.message:="保存できませんでした。"
End if
