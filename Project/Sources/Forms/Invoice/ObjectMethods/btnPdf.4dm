// PDFに保存
var $r : Object
var $doc : Text
$doc:=Select document(Replace string(Form.head.studentName; " 様"; "")+"_請求書.pdf"; ".pdf"; "請求書（PDF）の保存先"; File name entry)
If (OK=1)
	$r:=Invoice_print(ds.Students.get(Form.studentID); File(Document; fk platform path).path)
	Form.message:=$r.success ? "PDF を保存しました。" : "PDF を保存できませんでした。"
End if
