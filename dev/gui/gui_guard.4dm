//%attributes = {"invisible":true}
// Safety net of the GUI harness, run in its own worker: whatever happens in
// the forms (a hung CALL FORM chain, an unexpected dialog), 4D quits itself
// after $seconds, so no run is left on the user's desktop.
#DECLARE($seconds : Integer)

DELAY PROCESS(Current process; $seconds*60)
LOG EVENT(Into system standard outputs; "GUARD quit after "+String($seconds)+" s"+Char(Line feed); Error message)
QUIT 4D
