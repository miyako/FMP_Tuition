//%attributes = {"invisible":true}
// Builds the billing file of one 請求データ作成履歴 run: one CSV line per
// 請求データ row with the student's bank account, for a collection agency
// (収納代行業者). The original file format is container data that fmptools
// cannot export, so this layout is a reconstruction (header line, UTF-8,
// CRLF). Fields containing a comma or a quote are quoted.

#DECLARE($batch : cs.BillingBatchesEntity) : Text

var $lines; $cols : Collection
var $b : cs.BillingsEntity
var $acc : cs.BankAccountsEntity
var $student : cs.StudentsEntity

$lines:=[]
$lines.push(Billing_csvLine(["請求データ管理ID"; "生徒管理ID"; "生徒氏名"; "生徒氏名フリガナ"; "支払方法"; "請求金額"; "金融機関コード"; "金融機関名"; "支店コード"; "支店名"; "口座種別"; "口座番号"; "口座名義"; "請求ファイル作成日"]))

For each ($b; $batch.billings.orderBy("legacyId asc"))
	$student:=$b.student
	$acc:=($student=Null) ? Null : $student.accounts.first()
	$cols:=[String($b.legacyId); String($b.studentFmRef)]
	If ($student=Null)
		$cols.push(""; "")
	Else
		$cols.push($student.name; $student.kana)
	End if
	$cols.push($b.paymentMethod; String($b.amount))
	If ($acc=Null)
		$cols.push(""; ""; ""; ""; ""; ""; "")
	Else
		$cols.push($acc.bankCode; $acc.bankName; $acc.branchCode; $acc.branchName; $acc.accountType; $acc.accountNumber; $acc.accountHolder)
	End if
	$cols.push(String($b.fileDate; "yyyy/MM/dd"))
	$lines.push(Billing_csvLine($cols))
End for each

return $lines.join(Char(Carriage return)+Char(Line feed))+Char(Carriage return)+Char(Line feed)
