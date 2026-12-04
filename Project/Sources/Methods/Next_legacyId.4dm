//%attributes = {"invisible":true}
// Next FileMaker-style serial (kp_*管理ID) for a dataclass with a legacyId attribute
#DECLARE($dataClassName : Text) : Integer

var $max : Variant
$max:=ds[$dataClassName].all().max("legacyId")
If ($max=Null)
	return 1
End if
return Num($max)+1
