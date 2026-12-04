//%attributes = {"invisible":true}
// Appends one entry (with the current window list) to /PACKAGE/shots/smoke.json
#DECLARE($entry : Object)

var $file : 4D.File
var $log; $list : Collection
var $i; $l; $t; $r; $b : Integer

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
$list:=[]
For ($i; 1; Size of array($windows))
	GET WINDOW RECT($l; $t; $r; $b; $windows{$i})
	$list.push({title: Get window title($windows{$i}); process: Window process($windows{$i}); size: [$r-$l; $b-$t]})
End for
$entry.windows:=$list
$file:=File("/PACKAGE/shots/smoke.json")
$file.parent.create()
$log:=$file.exists ? JSON Parse($file.getText()) : []
$log.push($entry)
$file.setText(JSON Stringify($log; *))
