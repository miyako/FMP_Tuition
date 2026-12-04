//%attributes = {"invisible":true}
// Global error handler of the GUI harness (installed with ek global): a
// runtime error is appended to /PACKAGE/shots/errors.log and written to
// stderr instead of popping a modal error dialog that would block the
// desktop and hang the capture (4dcli: "a runtime error during a GUI capture
// is a modal dialog, not a log line"). No parameters (4dcli).
var $errors : Collection
var $line : Text
var $file : 4D.File

ON ERR CALL(""; ek local)
$errors:=Last errors
$line:=String(Current date; "yyyy/MM/dd")+" "+String(Current time; HH MM SS)+" "+Error method+":"+String(Error line)+" "+((($errors=Null) || ($errors.length=0)) ? "?" : String($errors[0].errCode)+" "+String($errors[0].message))+" | "+Error formula
$file:=File("/PACKAGE/shots/errors.log")
$file.parent.create()
$file.setText(($file.exists ? $file.getText() : "")+$line+Char(Line feed))
LOG EVENT(Into system standard outputs; "ERROR "+$line+Char(Line feed); Error message)
ON ERR CALL("gui_on_err"; ek global)
