//%attributes = {"invisible":true}
// Opens a form as a blocking modal dialog in a window sized to the form
// (never a bare blocking DIALOG: it renders into a 600x450 default window,
// 4dstartup skill "Hub Start Screen"). Returns True when the dialog was
// accepted. Mutations of $data are visible to the caller.

#DECLARE($formName : Text; $title : Text; $data : Object) : Boolean

var $win; $i : Integer
var $accepted : Boolean

$win:=Open form window($formName; Movable form dialog box; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $win)
DIALOG($formName; $data)
$accepted:=(OK=1)

// 4D does not close the window when the dialog ends
ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	If ($windows{$i}=$win)
		CLOSE WINDOW($win)
		break
	End if
End for

return $accepted
