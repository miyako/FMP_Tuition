//%attributes = {"invisible":true}
// Loads an entity (or Null) into the editor pane of Courses / Materials
#DECLARE($e : 4D.Entity)

Form.edit:=$e
Form.ddAvail:=DD_make(App_lists("availability"); ($e=Null) ? "提供中" : (($e.availability="") ? "提供中" : $e.availability))
Case of
	: ($e=Null)
		Form.editTitle:="一覧から選択するか、新規を押してください"
	: ($e.isNew())
		Form.editTitle:="新規登録"
	Else
		Form.editTitle:="編集："+$e.name
End case
Form.message:=""
