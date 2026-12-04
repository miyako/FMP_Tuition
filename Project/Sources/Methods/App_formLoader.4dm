//%attributes = {"invisible":true}
// Name of the project method that a form's On Load runs ("" when none).
// Lets the headless render (dev/gui/render_all) run the same code.
#DECLARE($formName : Text) : Text
Case of
	: ($formName="Students")
		return "Students_load"
	: ($formName="StudentDetail")
		return "StudentDetail_load"
	: ($formName="Courses") || ($formName="Materials")
		return "Master_apply"
	: ($formName="Charges")
		return "Charges_load"
	: ($formName="TuitionRegister")
		return "Tuition_load"
	: ($formName="MaterialPurchase")
		return "MaterialPurchase_load"
	: ($formName="Batches")
		return "Batches_load"
	: ($formName="Invoice")
		return "Invoice_load"
	: ($formName="About")
		return "About_load"
End case
return ""
