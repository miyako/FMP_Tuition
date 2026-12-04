//%attributes = {"invisible":true}
// On Load of Batches (請求データ作成履歴)
Form.batches:=ds.BillingBatches.all().orderBy("createdAt desc")
Form.countText:=String(Form.batches.length)+" 件の請求データ作成履歴"
Form.current:=Form.batches.first()
Batches_select
