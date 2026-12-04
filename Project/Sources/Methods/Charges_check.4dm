//%attributes = {"invisible":true}
// 全選択 / 全選択クリア of the データ作成 checkboxes on the displayed rows.
// Checking only marks rows that can be billed (未請求 with a payment method).
#DECLARE($on : Boolean)

var $c : cs.ChargesEntity
var $target : cs.ChargesSelection

If ($on)
	$target:=Form.charges.query("status = :1 and (paymentMethod = :2 or paymentMethod = :3)"; "未請求"; "現金"; "口座振込")
Else
	$target:=ds.Charges.query("billingFlag = true")
End if
For each ($c; $target)
	$c.billingFlag:=$on
	$c.save()
End for each
Form.message:=$on ? String($target.length)+" 件にチェックしました（未請求・支払方法設定済みの明細）。" : "チェックをすべて外しました。"
Form.charges:=Form.charges  // redraw the checkboxes
Charges_refresh
