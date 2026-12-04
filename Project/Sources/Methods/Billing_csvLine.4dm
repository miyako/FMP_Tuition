//%attributes = {"invisible":true}
// One CSV line; values with a comma, quote or line break are quoted
#DECLARE($values : Collection) : Text

var $out : Collection
var $v : Text

$out:=[]
For each ($v; $values)
	If (Position(","; $v)>0) || (Position("\""; $v)>0) || (Position(Char(Line feed); $v)>0) || (Position(Char(Carriage return); $v)>0)
		$out.push("\""+Replace string($v; "\""; "\"\"")+"\"")
	Else
		$out.push($v)
	End if
End for each
return $out.join(",")
