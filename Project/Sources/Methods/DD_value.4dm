//%attributes = {"invisible":true}
// Selected value of an object-based dropdown; read from index, never from
// currentValue (it can keep the placeholder — 4dform dropdown reference)
#DECLARE($dd : Object) : Variant

If ($dd=Null)
	return ""
End if
If (Num($dd.index)<0) || (Num($dd.index)>=$dd.values.length)
	return ""
End if
return $dd.values[$dd.index]
