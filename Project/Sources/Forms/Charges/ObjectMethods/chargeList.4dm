// データ作成 checkbox: save the row; double click opens the student
Case of
	: (FORM Event.code=On Data Change)
		If (Form.current#Null)
			Form.current.save()
		End if
		Charges_refresh
	: (FORM Event.code=On Double Clicked)
		If (Form.current#Null) && (Form.current.student#Null)
			Student_open(Form.current.student)
			Charges_apply
		End if
	: (FORM Event.code=On Selection Change)
		Charges_refresh
End case
