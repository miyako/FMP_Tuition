//%attributes = {"invisible":true}
// Headless render of every screen form (tool4d, no window): FORM LOAD with
// the capture data, the form's own On Load method (App_formLoader), then
// FORM SCREENSHOT -> /PACKAGE/shots/loaded_<Form>.png, plus the static
// template -> /PACKAGE/shots/static_<Form>.png.
// What it shows: inputs, dropdowns and texts with live values; what it does
// not: button captions and list box rows are blank in a FORM LOAD render on
// 21.2 LTS (100695) — compare with the static template (FINDINGS.md).
var $name; $loader : Text
var $pict : Picture
var $data : Object

ON ERR CALL("dump_on_err"; ek local)
SeedData(True)
Folder("/PACKAGE/shots").create()
For each ($name; Folder("/PACKAGE/Project/Sources/Forms").folders().extract("name"))
	If ($name#"InvoicePrint")
		FORM SCREENSHOT($name; $pict; 1)
		WRITE PICTURE FILE(File("/PACKAGE/shots/static_"+$name+".png").platformPath; $pict; ".png")
		$data:=gui_factory($name)
		ON ERR CALL("dump_on_err"; ek local)  // gui_factory installs the GUI handler
		FORM LOAD($name; $data)
		$loader:=App_formLoader($name)
		If ($loader#"")
			EXECUTE METHOD($loader)
		End if
		FORM SCREENSHOT($pict)
		WRITE PICTURE FILE(File("/PACKAGE/shots/loaded_"+$name+".png").platformPath; $pict; ".png")
		FORM UNLOAD
		LOG EVENT(Into system standard outputs; "rendered "+$name+Char(Line feed))
	End if
End for each
QUIT 4D
