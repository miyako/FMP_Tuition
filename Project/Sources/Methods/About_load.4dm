//%attributes = {"invisible":true}
// On Load of About
Form.body:="「月謝管理」は、生徒の月謝と教材料金の請求管理を行うアプリです。生徒ごと・支払方法ごとに合算した請求データを作成し、収納代行業者への請求依頼に利用できます。"+Char(Line feed)+Char(Line feed)+\
	"このプロジェクトは Claris FileMaker のサンプル App「月謝管理」（提供：株式会社Pepo、Claris サンプル App 0118）を 4D 21.2 に移植したデモです。オリジナルの作者・Claris による承認や保証を意味するものではありません。"+Char(Line feed)+Char(Line feed)+\
	"サンプルデータはオリジナルの .fmp12 から抽出したものです。日付は、最新の利用月が先月になるよう月単位でずらしています（生年月日を除く）。"+Char(Line feed)+Char(Line feed)+\
	"4D "+Application version(*)+" / データ: 生徒 "+String(ds.Students.all().length)+" 名、利用明細 "+String(ds.Charges.all().length)+" 件"
