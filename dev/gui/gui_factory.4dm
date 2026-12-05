//%attributes = {"invisible":true}
// Form-data factory of dialog_screenshot_with_data (GUI harness only).
// Installs the global error handler first, so an error in On Load is logged
// instead of blocking the capture behind a modal dialog.
#DECLARE($formName : Text) : Object

ON ERR CALL("gui_on_err"; ek global)
gui_scheme
CALL WORKER("gui_guard"; Formula(gui_guard); 60)

Case of
	: ($formName="Courses") || ($formName="Materials")
		return {dataClass: $formName}
	: ($formName="StudentDetail")
		return {student: ds.Students.query("legacyId = 127").first()}
	: ($formName="MaterialPurchase")
		return {studentID: ds.Students.query("legacyId = 127").first().id}
	: ($formName="Invoice")
		return {studentID: ds.Students.query("legacyId = 129").first().id}
End case
return {}
