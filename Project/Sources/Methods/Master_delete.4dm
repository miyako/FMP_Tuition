//%attributes = {"invisible":true}
// Deletes a course / material unless rows still use it. Returns "" or the reason.
#DECLARE($e : 4D.Entity) : Text

var $used : Integer
Case of
	: ($e.getDataClass().getInfo().name="Courses")
		$used:=$e.students.length
	: ($e.getDataClass().getInfo().name="Materials")
		$used:=$e.charges.length
End case
If ($used>0)
	return "使用中のため削除できません（"+String($used)+" 件）。提供状況を「廃止」にしてください。"
End if
If ($e.drop().success)
	return ""
End if
return "削除できませんでした。"
