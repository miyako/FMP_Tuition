// 請求データ作成履歴 row

Class extends Entity

// label of the billing file column: the generated file name, or — for the
// runs seeded from the FileMaker sample — the container token, because
// fmptools cannot export container content
Function get fileLabel() : Text
	If (This.fileName#"")
		return This.fileName
	End if
	return "（FileMaker コンテナ "+This.containerToken+"）"
