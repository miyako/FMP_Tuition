//%attributes = {"invisible":true}
// Amount and payment method line of the 教材購入 dialog
var $s : cs.StudentsEntity
var $m : cs.MaterialsEntity
$s:=MaterialPurchase_student
$m:=MaterialPurchase_material
Form.info:=(($m=Null) ? "教材を選択してください" : String($m.price; "###,##0")+" 円（税込）")+(($s=Null) ? "" : "　支払方法："+(($s.paymentMethod="") ? "未設定" : $s.paymentMethod))
