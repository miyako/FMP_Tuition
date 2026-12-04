//%attributes = {"invisible":true}
// One step of gui_smoke, executed by CALL FORM in the hub's form context.
// Steps 1-5 run the hub tiles' exact statements; step 6 queues a capture in
// every window (each runs in its own form context, in queue order); step 7
// drives the billing flow in the 利用明細 window and captures it again.
#DECLARE($n : Integer)

var $titles : Collection
var $hub; $i : Integer
var $title : Text

$hub:=gui_window(App_title)
Case of
	: ($n=1)
		OpenWindow("Students"; "生徒"; {})  // = Home/ObjectMethods/tileStudents
	: ($n=2)
		OpenWindow("Courses"; "コース/月謝"; {dataClass: "Courses"})  // tileCourses
	: ($n=3)
		OpenWindow("Materials"; "教材"; {dataClass: "Materials"})  // tileMaterials
	: ($n=4)
		OpenWindow("Charges"; "利用明細"; {})  // tileCharges
	: ($n=5)
		OpenWindow("Batches"; "請求データ作成履歴"; {})  // tileBatches
	: ($n=6)
		OpenWindow("Charges"; "利用明細"; {})  // second click: must reuse, not duplicate
	: ($n=7)
		$titles:=[App_title; "生徒"; "コース/月謝"; "教材"; "利用明細"; "請求データ作成履歴"]
		For each ($title; $titles)
			CALL FORM(gui_window($title); Formula(gui_shot); $title)
		End for each
	: ($n=8)
		CALL FORM(gui_window("利用明細"); Formula(gui_charges_flow))
	: ($n=9)
		CALL FORM(gui_window("利用明細"); Formula(gui_shot); "利用明細_after")
	: ($n=10)
		gui_log({step: "done"})
		QUIT 4D
		return
End case
gui_log({step: "step "+String($n)})
CALL FORM($hub; Formula(gui_step); $n+1)
