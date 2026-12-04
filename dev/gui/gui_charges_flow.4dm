//%attributes = {"invisible":true}
// Runs in the 利用明細 form context: the statements of 全選択 and of
// 請求データ作成 after its CONFIRM (a CONFIRM would block the run, so the
// confirmed branch is executed directly), then the list refresh.
var $r : Object

Charges_check(True)  // = btnCheckAll
gui_log({step: "checked"; checkedText: Form.checkedText; message: Form.message})
$r:=Billing_create(ds.Charges.query("billingFlag = true"); Current date)  // = btnBilling, confirmed
Form.message:=$r.message
Charges_apply
gui_log({step: "billed"; result: $r; summaryText: Form.summaryText})
