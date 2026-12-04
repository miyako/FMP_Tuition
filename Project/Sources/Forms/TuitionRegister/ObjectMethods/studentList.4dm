// checkbox: save the flag
If (FORM Event.code=On Data Change) && (Form.current#Null)
	Form.current.save()
	Tuition_refresh
End if
