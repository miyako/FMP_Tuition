//%attributes = {"invisible":true}
// Form data of one invoice detail line
#DECLARE($c : cs.ChargesEntity) : Object

return {useDate: String($c.useDate; "yyyy/MM/dd"); kind: $c.chargeKind; itemName: $c.itemName; \
	status: $c.status; amountText: String($c.amount; "###,###,##0")+" 円"}
