// 請求データ作成 — billing data from the checked rows
var $checked : cs.ChargesSelection
var $r : Object
$checked:=ds.Charges.query("billingFlag = true")
If ($checked.length=0)
	Form.message:="データ作成にチェックした明細がありません。"
	return
End if
CONFIRM("チェックした "+String($checked.length)+" 件の明細から請求データを作成しますか？"; "作成"; "キャンセル")
If (OK=1)
	$r:=Billing_create($checked; Current date)
	Form.message:=$r.message
	Charges_apply
End if
