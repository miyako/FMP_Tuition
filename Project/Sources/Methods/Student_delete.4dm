//%attributes = {"invisible":true}
// Deletes a student with its bank accounts, usage rows and billing data.
// Returns "" on success, otherwise the reason.
#DECLARE($s : cs.StudentsEntity) : Text

var $status : Object

ds.startTransaction()
$s.accounts.drop()
$s.charges.drop()
$s.billings.drop()
$status:=$s.drop()
If ($status.success)
	ds.validateTransaction()
	return ""
End if
ds.cancelTransaction()
return "削除できませんでした（他のユーザーが編集中の可能性があります）。"
