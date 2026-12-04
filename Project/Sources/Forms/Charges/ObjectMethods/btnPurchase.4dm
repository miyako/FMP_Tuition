// 教材購入
var $data : Object
$data:={studentID: (Form.current=Null) ? 0 : Form.current.studentID}
If (OpenModal("MaterialPurchase"; "教材購入"; $data))
	Charges_init
End if
Charges_apply
