// 登録
var $r : Object
$r:=Material_purchase(MaterialPurchase_student; MaterialPurchase_material; Form.useDate)
Form.message:=$r.message
If ($r.success)
	ACCEPT
End if
