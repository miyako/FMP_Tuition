// 請求書 — per-student invoice of the unsettled rows
If (Not(StudentDetail_save))
	return
End if
OpenModal("Invoice"; "生徒別請求書"; {studentID: Form.student.id})
