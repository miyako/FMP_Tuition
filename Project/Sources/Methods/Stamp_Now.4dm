//%attributes = {"invisible":true}
// FileMaker-style timestamp text "yyyy/MM/dd HH:mm:ss" (note: MM = month;
// lowercase mm is minutes in 4D's ICU patterns)
#DECLARE() : Text

return String(Current date; "yyyy/MM/dd")+" "+String(Current time; HH MM SS)
