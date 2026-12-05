//%attributes = {"invisible":true}
// GUI smoke test of the real user path (4D without --headless, --skip-onstartup):
// opens the hub through the production Start method, then — in the hub's
// form context, as a click would — runs each tile's exact statement
// (OpenWindow(...)), captures every window from inside its own form, logs
// window rects against the form canvas, drives the 利用明細 billing flow
// in its form context, and quits. Results: /PACKAGE/shots/smoke.json.
// No synthetic clicks (they never reach a background 4D — 4dform skill).

var $win; $i : Integer

ON ERR CALL("gui_on_err"; ek global)
gui_scheme
CALL WORKER("gui_guard"; Formula(gui_guard); 90)
SeedData(True)
If (File("/PACKAGE/shots/smoke.json").exists)
	File("/PACKAGE/shots/smoke.json").delete()
End if 

// --startup-method runs in process 1: call Start's worker branch directly
// (a CALL WORKER(1) hop from process 1 would never run — 4dstartup)
Start({})

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	If (Get window title($windows{$i})=App_title)
		$win:=$windows{$i}
	End if
End for
gui_log({step: "start"; hub: $win})
CALL FORM($win; Formula(gui_step); 1)
