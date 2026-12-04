//%attributes = {"invisible":true}
// On Load of StudentDetail: dropdowns, bank account, usage rows
var $acc : cs.BankAccountsEntity
var $names : Collection

$names:=ds.Courses.query("isClosed = false or id = :1"; Num(Form.student.courseID)).orderBy("legacyId asc").name
Form.ddCourse:=DD_make([""].concat($names); (Form.student.course=Null) ? "" : Form.student.course.name)
Form.ddPayment:=DD_make(App_lists("paymentMethods"); (Form.student.paymentMethod="") ? "未設定" : Form.student.paymentMethod)
Form.ddStatus:=DD_make(App_lists("enrollStatus"); (Form.student.enrollStatus="") ? "在籍" : Form.student.enrollStatus)
$acc:=(Form.student.isNew()) ? Null : Form.student.accounts.first()
If ($acc=Null)
	$acc:=ds.BankAccounts.new()
	$acc.accountType:="普通"
End if
Form.account:=$acc
Form.ddAcctType:=DD_make(App_lists("accountTypes"); $acc.accountType)
Form.message:=""
StudentDetail_refresh
