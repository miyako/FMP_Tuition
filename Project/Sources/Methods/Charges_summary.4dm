//%attributes = {"invisible":true}
// Count line of the 利用明細 list, as on the original layout:
// 合計：51件 ( 未設定：4件　現金支払：15件　口座振込：32件 / 未請求：26件　未入金：25件　入金済：0件　NG：0件 )
// Returns {total; unset; cash; transfer; unbilled; unpaid; paid; ng; text}

#DECLARE($charges : cs.ChargesSelection) : Object

var $r : Object

$r:={total: 0; unset: 0; cash: 0; transfer: 0; unbilled: 0; unpaid: 0; paid: 0; ng: 0; text: ""}
If ($charges#Null)
	$r.total:=$charges.length
	$r.unset:=$charges.query("paymentMethod = :1 or paymentMethod = :2"; "未設定"; "").length
	$r.cash:=$charges.query("paymentMethod = :1"; "現金").length
	$r.transfer:=$charges.query("paymentMethod = :1"; "口座振込").length
	$r.unbilled:=$charges.query("status = :1"; "未請求").length
	$r.unpaid:=$charges.query("status = :1"; "未入金").length
	$r.paid:=$charges.query("status = :1"; "入金済").length
	$r.ng:=$charges.query("status = :1"; "NG").length
End if
$r.text:="合計："+String($r.total)+"件 ( 未設定："+String($r.unset)+"件　現金支払："+String($r.cash)+"件　口座振込："+String($r.transfer)+"件 / 未請求："+String($r.unbilled)+"件　未入金："+String($r.unpaid)+"件　入金済："+String($r.paid)+"件　NG："+String($r.ng)+"件 )"
return $r
