//%attributes = {"invisible":true}
// Whole-project compile (4dcli "Compile Check"): writes /PACKAGE/compile.json
// and prints one COMPILE line per error/warning, then COMPILE: PASS|FAIL.
var $r : Object
var $e : Object

MESSAGES OFF  // the compiler's progress MESSAGE can abort a tool4d run
$r:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
File("/PACKAGE/compile.json").setText(JSON Stringify($r; *))
For each ($e; ($r.errors=Null) ? [] : $r.errors)
	LOG EVENT(Into system standard outputs; "COMPILE "+($e.isError ? "error" : "warning")+" "+String($e.code.path)+":"+String($e.lineInFile)+" "+String($e.message)+Char(Line feed))
End for each
LOG EVENT(Into system standard outputs; "COMPILE: "+($r.success ? "PASS" : "FAIL")+Char(Line feed))
QUIT 4D
