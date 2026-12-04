//%attributes = {"invisible":true}
// Value lists of the original solution (FileMaker value lists are not
// extractable from the .fmp12; reconstructed from the data and the screenshots)
#DECLARE($name : Text) : Collection

Case of
	: ($name="paymentMethods")
		return ["未設定"; "現金"; "口座振込"]
	: ($name="statuses")
		return ["未請求"; "未入金"; "入金済"; "NG"]
	: ($name="availability")
		return ["提供中"; "廃止"]
	: ($name="enrollStatus")
		return ["在籍"; "退会"]
	: ($name="accountTypes")
		return ["普通"; "当座"]
End case
return []
