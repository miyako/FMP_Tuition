// 全選択クリア
var $s : cs.StudentsEntity
For each ($s; Form.students)
	$s.tuitionFlag:=False
	$s.save()
End for each
Tuition_refresh
