// 教材購入 — for this student
If (Not(StudentDetail_save))
	return
End if
If (OpenModal("MaterialPurchase"; "教材購入"; {studentID: Form.student.id}))
	Form.message:="教材購入を登録しました。"
End if
StudentDetail_refresh
