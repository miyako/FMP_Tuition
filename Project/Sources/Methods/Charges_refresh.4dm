//%attributes = {"invisible":true}
// Count lines of the 利用明細 form
var $checked : Integer
Form.summaryText:=Charges_summary(Form.charges).text
$checked:=ds.Charges.query("billingFlag = true").length
Form.checkedText:="データ作成："+String($checked)+" 件"+((Form.selected=Null) ? "" : "　選択："+String(Form.selected.length)+" 件")
