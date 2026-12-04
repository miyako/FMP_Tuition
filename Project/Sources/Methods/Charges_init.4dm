//%attributes = {"invisible":true}
// Filter dropdowns of the 利用明細 form (months present in the data)
var $months : Collection
var $d : Date
var $m : Text

$months:=[]
For each ($d; ds.Charges.all().distinct("useDate"))
	$m:=String($d; "yyyy/MM")
	If ($months.indexOf($m)<0)
		$months.push($m)
	End if
End for each
$months:=$months.orderBy(ck descending)
If (Form.ddMonth=Null)
	Form.search:=""
	Form.ddMonth:=DD_make(["すべて"].concat($months); "すべて")
	Form.ddKind:=DD_make(["すべて"; "【月謝】"; "【教材】"]; "すべて")
	Form.ddPayFilter:=DD_make(["すべて"].concat(App_lists("paymentMethods")); "すべて")
	Form.ddStatusFilter:=DD_make(["すべて"].concat(App_lists("statuses")); "すべて")
	Form.ddPayEdit:=DD_make([""].concat(App_lists("paymentMethods")); "")
	Form.ddStatusEdit:=DD_make([""].concat(App_lists("statuses")); "")
	Form.paidEdit:=!00-00-00!
	Form.message:=""
Else
	Form.ddMonth:=DD_make(["すべて"].concat($months); DD_value(Form.ddMonth))
End if
