//%attributes = {"invisible":true}
// Date value from sampleData.json, moved by $months; "" -> empty date.
// JSON Parse already returns a Date for a plain "yyyy-MM-dd" string (and
// Text for ""), so the parameter is a Variant: typing it Text fails at run
// time with [54] Argument types are incompatible, reported as a bare
// "Syntax error" [48] (measured on 21.2 LTS 100695; the LSP cannot see it).
#DECLARE($value : Variant; $months : Integer) : Date

var $d : Date

Case of
	: (Value type($value)=Is date)
		$d:=$value
	: (Value type($value)=Is text)
		If ($value="")
			return !00-00-00!
		End if
		$d:=Date($value)
	Else
		return !00-00-00!
End case
If ($d=!00-00-00!)
	return $d
End if
return Add to date($d; 0; $months; 0)
