//%attributes = {"invisible":true}
// 利用明細: applies the filters (quick search, month, kind, payment, status)
var $sel : cs.ChargesSelection
var $v : Text
var $first; $last : Date

$sel:=ds.Charges.all()
If (String(Form.search)#"")
	$v:="@"+Form.search+"@"
	$sel:=$sel.query("student.name = :1 or student.kana = :1 or itemName = :1 or category = :1"; $v)
End if
$v:=DD_value(Form.ddMonth)
If ($v#"") && ($v#"すべて")
	$first:=Date(Replace string($v; "/"; "-")+"-01")
	$last:=Add to date($first; 0; 1; -1)
	$sel:=$sel.query("useDate >= :1 and useDate <= :2"; $first; $last)
End if
$v:=DD_value(Form.ddKind)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("chargeKind = :1"; $v)
End if
$v:=DD_value(Form.ddPayFilter)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("paymentMethod = :1"; $v)
End if
$v:=DD_value(Form.ddStatusFilter)
If ($v#"") && ($v#"すべて")
	$sel:=$sel.query("status = :1"; $v)
End if
Form.charges:=$sel.orderBy("useDate desc, legacyId desc")
Charges_refresh
