//%attributes = {"invisible":true}
// ON ERR CALL handler of the headless runs: reports the error on stderr as an
// "ERROR" line (dev/run-tests.sh fails on any) instead of a dialog.
// Called with no parameters (4dcli skill).
var $first : Object
var $errors : Collection

ON ERR CALL(""; ek local)  // a failure in here must not re-enter
$errors:=Last errors
$first:=(($errors=Null) || ($errors.length=0)) ? {errCode: 0; message: "?"} : $errors[0]
LOG EVENT(Into system standard outputs; "ERROR in "+Error method+":"+String(Error line)+" ("+String($first.errCode)+"): "+String($first.message)+" | "+Error formula+Char(Line feed); Error message)
