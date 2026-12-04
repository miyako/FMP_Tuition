//%attributes = {"invisible":true}
// Title and usage rows of StudentDetail
var $sum : Object
Form.title:=(Form.student.isNew()) ? "生徒の新規登録" : Form.student.name+"（"+Form.student.kana+"）"
If (Form.student.isNew())
	Form.charges:=ds.Charges.newSelection()
Else
	Form.charges:=Form.student.charges.orderBy("useDate desc, legacyId desc")
End if
$sum:=Charges_summary(Form.charges)
Form.chargesSum:=String($sum.total)+" 件　未請求 "+String($sum.unbilled)+" 件　未入金 "+String($sum.unpaid)+" 件　合計 "+String(Num(Form.charges.sum("amount")); "###,###,##0")+" 円"
