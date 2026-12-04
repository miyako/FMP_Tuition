//%attributes = {"invisible":true}
// 請求データ作成履歴: billing rows and CSV of the selected run
If (Form.current=Null)
	Form.billings:=ds.Billings.newSelection()
	Form.csvText:=""
Else
	Form.billings:=Form.current.billings.orderBy("legacyId asc")
	Form.csvText:=(Form.current.csvText#"") ? Form.current.csvText : "この履歴は FileMaker のサンプルデータから移行したものです。請求ファイル（コンテナ "+Form.current.containerToken+"）は .fmp12 から抽出できないため表示できません。"
End if
