//%attributes = {"invisible":true}
// Opens a form non-blocking in its own window of the current process, or
// brings an existing window with the same title to the front (hub pattern,
// 4dstartup skill). The only place besides Start and OpenModal that calls
// DIALOG; dev/run-tests.sh gates that statically.

#DECLARE($formName : Text; $title : Text; $data : Object)

var $i; $win : Integer

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$win:=$windows{$i}
	If (Window process($win)=Current process) && (Get window title($win)=$title)
		BRING TO FRONT($win)
		return
	End if
End for

$win:=Open form window($formName; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $win)
DIALOG($formName; ($data=Null) ? {} : $data; *)
