// 全選択
var $s : cs.StudentsEntity
For each ($s; Form.students)
	$s.tuitionFlag:=True
	$s.save()
End for each
Tuition_refresh
