// 明細を削除 (the safe choice is the default button)
var $sel : cs.ChargesSelection
$sel:=Form.selected
If ($sel=Null) || ($sel.length=0)
	Form.message:="削除する明細を選択してください。"
	return
End if
CONFIRM("選択した "+String($sel.length)+" 件の明細を削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	$sel.drop()
	Form.message:=String($sel.length)+" 件の明細を削除しました。"
	Charges_apply
End if
