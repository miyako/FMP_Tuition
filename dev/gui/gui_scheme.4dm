//%attributes = {"invisible":true}
// GUI harness: applies the colour scheme requested by run-gui.sh
// (/PACKAGE/shots/scheme.txt = "light" | "dark"). SET APPLICATION COLOR
// SCHEME is the reliable lever: an agent-launched 4D does not follow an OS
// appearance toggle (FMP_WidgetDB FINDINGS).
var $file : 4D.File
var $scheme : Text

$file:=File("/PACKAGE/shots/scheme.txt")
If ($file.exists)
	$scheme:=Replace string(Replace string($file.getText(); Char(Line feed); ""); Char(Carriage return); "")
	If ($scheme="light") || ($scheme="dark")
		SET APPLICATION COLOR SCHEME($scheme)
	End if
End if
