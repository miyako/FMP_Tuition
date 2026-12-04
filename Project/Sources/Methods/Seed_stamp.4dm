//%attributes = {"invisible":true}
// FileMaker timestamp text "2022/12/16 14:27:30" with its date part moved by
// $months (used for the billing history, which is shown next to shifted dates)
#DECLARE($stamp : Text; $months : Integer) : Text

var $parts : Collection
var $d : Date

$parts:=Split string($stamp; " ")
If ($parts.length#2)
	return $stamp
End if
$d:=Date(Replace string($parts[0]; "/"; "-"))
If ($d=!00-00-00!)
	return $stamp
End if
return String(Add to date($d; 0; $months; 0); "yyyy/MM/dd")+" "+$parts[1]
