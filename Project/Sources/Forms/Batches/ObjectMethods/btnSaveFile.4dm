// ファイル保存 — write the selected run's CSV file
var $doc : Text
var $file : 4D.File
If (Form.current=Null) || (Form.current.csvText="")
	ALERT("この履歴には保存できる請求ファイルがありません（FileMaker のサンプルデータのファイルは移行できません）。")
	return
End if
$doc:=Select document(Form.current.fileName; ".csv"; "請求ファイルの保存先"; File name entry)
If (OK=1)
	$file:=File(Document; fk platform path)
	$file.setText(Form.current.csvText; "UTF-8"; Document unchanged)
End if
