//%attributes = {"invisible":true}
// Prints the per-student invoice (生徒別請求書) to a PDF file with the classic
// print engine (Write Pro is not usable headless — 4dcli skill). The
// InvoicePrint form has a header, a one-line detail and a footer area; the
// detail is printed once per line, with a page break and a repeated header
// when the page is full.
//
// $path: POSIX path of the PDF to write. Returns {success; lines; total; path}

#DECLARE($student : cs.StudentsEntity; $path : Text) : Object

var $lines : cs.ChargesSelection
var $c : cs.ChargesEntity
var $head; $result : Object
var $used; $h : Integer
var $file : 4D.File

$result:={success: False; lines: 0; total: 0; path: $path}
If ($student=Null) || ($path="")
	return $result
End if

$lines:=Invoice_lines($student)
$head:=Invoice_header($student; $lines)
$file:=File($path; fk posix path)
If ($file.exists)
	$file.delete()
End if

SET PRINT OPTION(Paper option; 595; 842)
SET PRINT OPTION(Destination option; 3; $file.platformPath)
OPEN PRINTING JOB
If (OK=1)
	$used:=Print form("InvoicePrint"; $head; Form header)
	For each ($c; $lines)
		If ($used>700)  // the detail area is 22 pt; keep room for the footer
			PAGE BREAK
			$used:=Print form("InvoicePrint"; $head; Form header)
		End if
		$h:=Print form("InvoicePrint"; Invoice_line($c); Form detail)
		$used+=$h
		$result.lines+=1
	End for each
	$h:=Print form("InvoicePrint"; $head; Form footer)
	CLOSE PRINTING JOB
	$result.success:=True
End if
$result.total:=$head.total
return $result
