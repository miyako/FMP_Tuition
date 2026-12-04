// 削除 — refused while rows still use it (set 提供状況 to 廃止 instead)
If (Form.edit=Null)
	return
End if
If (Form.edit.isNew())
	Master_edit(Null)
	return
End if
CONFIRM("「"+Form.edit.name+"」を削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	Form.message:=Master_delete(Form.edit)
	If (Form.message="")
		Master_edit(Null)
		Master_apply
	End if
End if
