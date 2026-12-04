//%attributes = {"invisible":true}
// Links seeded 請求データ to the 請求データ作成履歴 run that produced them.
// FileMaker matched them on the creation stamp (請求データ作成日時_照合用); the
// history row is created a few seconds after its billing rows, so a billing
// belongs to the first history row created at or after its stamp on the
// same day. Recomputes recordCount / totalAmount of every batch.

var $b; $batch : Object
var $candidates : cs.BillingBatchesSelection

For each ($b; ds.Billings.query("batchID = 0"))
	$candidates:=ds.BillingBatches.query("createdAt >= :1 and createdAt <= :2"; $b.batchStamp; Substring($b.batchStamp; 1; 10)+" 99").orderBy("createdAt asc")
	If ($candidates.length>0)
		$b.batchID:=$candidates.first().id
		$b.save()
	End if
End for each

For each ($batch; ds.BillingBatches.all())
	$batch.recordCount:=$batch.billings.length
	$batch.totalAmount:=Num($batch.billings.sum("amount"))
	$batch.save()
End for each
