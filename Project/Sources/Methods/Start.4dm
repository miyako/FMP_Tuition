// FMP_Tuition — 月謝管理 (4D port of Claris FileMaker sample app 0118)
// Startup entry point; non-blocking start window pattern (4dstartup skill).

#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom; $i : Integer

If (Count parameters=0)
	// Seed before the hop: in tool4d (and whenever process 1 does not idle
	// back into its queue) the CALL WORKER(1) task never runs, and the
	// database would stay empty. SeedData is silent and self-skipping.
	SeedData(True)
	CALL WORKER(1; Current method name; {})
	return
End if

// worker 1 from here on
SET MENU BAR(1)

$title:=App_title
ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

$window:=Open form window("Home"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Home"; $params; *)
