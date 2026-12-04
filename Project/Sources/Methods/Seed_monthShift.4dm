//%attributes = {"invisible":true}
// Number of months the sample's business dates are moved forward: the month
// of the newest usage date (利用日) becomes the month before the current one,
// so the demo opens with "last month's" activity and the current month is
// free for 月謝登録. Day-of-month is kept (Add to date clamps month ends).
#DECLARE($charges : Collection) : Integer

var $anchor; $d : Date
var $c : Object

For each ($c; $charges)
	$d:=Seed_date($c.useDate; 0)  // JSON Parse already typed "yyyy-MM-dd" as a Date
	If ($d>$anchor)
		$anchor:=$d
	End if
End for each

If ($anchor=!00-00-00!)
	return 0
End if
return ((Year of(Current date)*12)+Month of(Current date)-1)-((Year of($anchor)*12)+Month of($anchor))
