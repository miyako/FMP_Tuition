// 削除 — the safe choice is the default button; the text carries the meaning
If (Form.student.isNew())
	CANCEL
	return
End if
CONFIRM("この生徒と、口座・利用明細・請求データをすべて削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	Form.message:=Student_delete(Form.student)
	If (Form.message="")
		CANCEL
	End if
End if
