//%attributes = {"invisible":true}
// Test assertion: one PASS line on stdout, or one FAIL line on stderr.
// LOG EVENT appends no line break, so every message ends with LF
// (line-oriented shell gates, 4dcli "Tips").
#DECLARE($t : Object; $name : Text; $ok : Boolean; $detail : Text)

If ($ok)
	$t.pass+=1
	LOG EVENT(Into system standard outputs; "PASS "+$name+Char(Line feed); Information message)
Else
	$t.fail+=1
	$t.failed.push($name)
	LOG EVENT(Into system standard outputs; "FAIL "+$name+" — "+$detail+Char(Line feed); Error message)
End if
