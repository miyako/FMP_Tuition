// 変更を適用 — 支払方法 / ステータス / 入金日 of the selected rows
var $n : Integer
If (Form.selected=Null) || (Form.selected.length=0)
	Form.message:="変更する明細を選択してください。"
	return
End if
$n:=Charges_applyEdit(Form.selected; {paymentMethod: DD_value(Form.ddPayEdit); status: DD_value(Form.ddStatusEdit); paidDate: Form.paidEdit})
Form.message:=String($n)+" 件の明細を変更しました。"
Charges_apply
