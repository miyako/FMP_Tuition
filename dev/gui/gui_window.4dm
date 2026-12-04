//%attributes = {"invisible":true}
// Window of the current process with this title (0 when none)
#DECLARE($title : Text) : Integer

var $i : Integer
ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	If (Get window title($windows{$i})=$title)
		return $windows{$i}
	End if
End for
return 0
