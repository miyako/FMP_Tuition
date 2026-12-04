//%attributes = {"invisible":true}
// Applies 支払方法 / ステータス / 入金日 to usage rows (the portal pop-ups of
// the original 利用明細 layout). $changes may carry paymentMethod, status and
// paidDate; empty text / empty date keeps the current value. Setting status
// 入金済 without a date stamps today as 入金日.
//
// Returns the number of saved rows

#DECLARE($charges : cs.ChargesSelection; $changes : Object) : Integer

var $c : cs.ChargesEntity
var $n : Integer
var $stamp : Text
var $paid : Date

If ($charges=Null) || ($changes=Null)
	return 0
End if
$stamp:=Stamp_Now
For each ($c; $charges)
	If (String($changes.paymentMethod)#"")
		$c.paymentMethod:=$changes.paymentMethod
	End if
	If (String($changes.status)#"")
		$c.status:=$changes.status
	End if
	$paid:=($changes.paidDate=Null) ? !00-00-00! : Date($changes.paidDate)
	If ($paid#!00-00-00!)
		$c.paidDate:=$paid
	Else
		If ($c.status="入金済") && ($c.paidDate=!00-00-00!)
			$c.paidDate:=Current date
		End if
	End if
	$c.modifiedAt:=$stamp
	$c.modifiedBy:=Current user
	If ($c.save().success)
		$n+=1
	End if
End for each
return $n
