//%attributes = {"invisible":true}
// Runs in a form's context (CALL FORM): captures the form, and logs the
// window size against the form canvas plus the form's state
#DECLARE($name : Text)

var $pict : Picture
var $l; $t; $r; $b; $w; $h : Integer
var $file : 4D.File
var $state : Object

FORM SCREENSHOT($pict)
$file:=File("/PACKAGE/shots/smoke_"+$name+".png")
$file.parent.create()
WRITE PICTURE FILE($file.platformPath; $pict; ".png")
GET WINDOW RECT($l; $t; $r; $b; Current form window)
FORM GET PROPERTIES(Current form name; $w; $h)
$state:={}
If (Form.summaryText#Null)
	$state.summaryText:=Form.summaryText
End if
If (Form.checkedText#Null)
	$state.checkedText:=Form.checkedText
End if
If (Form.countText#Null)
	$state.countText:=Form.countText
End if
If (Form.message#Null)
	$state.message:=Form.message
End if
gui_log({step: "shot"; name: $name; form: Current form name; window: [$r-$l; $b-$t]; canvas: [$w; $h]; state: $state})
