#!/usr/bin/env python3
"""Build Resources/sampleData.json from the fmp2json dump of 月謝管理.fmp12.

usage: python3 -I dev/make_sample_data.py output/fmp.json Resources/sampleData.json

* Field names are mapped to the 4D catalog names (see Documentation/Port-mapping.md).
* FileMaker Private Use Area characters (U+E000-U+F8FF) are stripped.
* Dates "2007/5/25" are normalised to ISO "2007-05-25" (the 4D seed converts them).
* Text values are kept verbatim; FileMaker framework columns (g_*, __z*__,
  sort helpers) are not ported.
* Foreign keys are kept as the legacy FileMaker numeric ids (kp_*/kf_*); the
  4D seed resolves them to longint relations and keeps the token when a row
  points at a deleted parent (orphan).
"""
import json
import re
import sys

PUA = re.compile("[-]")


def clean(v):
    if isinstance(v, str):
        v = PUA.sub("", v)
    return v


def text(r, k):
    v = clean(r.get(k))
    return "" if v is None else str(v)


def num(r, k):
    v = clean(r.get(k))
    if v is None or v == "":
        return 0
    f = float(v)
    return int(f) if f.is_integer() else f


def date(r, k):
    v = text(r, k)
    if not v:
        return ""
    m = re.fullmatch(r"(\d{4})/(\d{1,2})/(\d{1,2})", v)
    if not m:
        raise ValueError(f"unexpected date {k}={v!r}")
    return f"{int(m[1]):04d}-{int(m[2]):02d}-{int(m[3]):02d}"


def stamps(r):
    return {
        "createdAt": text(r, "作成情報タイムスタンプ"),
        "createdBy": text(r, "作成者"),
        "modifiedAt": text(r, "修正情報タイムスタンプ"),
        "modifiedBy": text(r, "修正者"),
    }


def main(src, dst):
    tables = {t["name"]: t["values"] for t in json.load(open(src, encoding="utf-8"))}

    courses = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_月謝コース管理ID"),
                    name=text(r, "コース"), monthlyFee=num(r, "月謝"),
                    availability=text(r, "提供状況"), isClosed=num(r, "isClosed") == 1,
                    **stamps(r)) for r in tables["月謝コース"]]

    materials = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_教材管理ID"),
                      category=text(r, "カテゴリ"), name=text(r, "名称"),
                      price=num(r, "金額"), availability=text(r, "提供状況"),
                      isClosed=num(r, "isClosed") == 1, **stamps(r))
                 for r in tables["教材"]]

    students = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_生徒管理ID"),
                     name=text(r, "生徒氏名"), kana=text(r, "生徒氏名フリガナ"),
                     birthDate=date(r, "生年月日"), postalCode=text(r, "郵便番号"),
                     address=text(r, "住所"), phone=text(r, "電話番号"),
                     email=text(r, "メールアドレス"), joinDate=date(r, "入会日"),
                     leaveDate=date(r, "退会日"), enrolled=num(r, "在籍_flg") == 1,
                     enrollStatus=text(r, "在籍状況"), paymentMethod=text(r, "支払方法"),
                     courseLegacyId=num(r, "kf_月謝コース管理ID"),
                     lastTuitionDate=date(r, "最終月謝登録日"),
                     tuitionFlag=num(r, "月謝登録_flg") == 1, **stamps(r))
                for r in tables["生徒"]]

    accounts = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_口座管理ID"),
                     studentLegacyId=num(r, "kf_生徒管理ID"),
                     bankName=text(r, "金融機関名"), bankCode=text(r, "金融機関コード"),
                     branchName=text(r, "支店名"), branchCode=text(r, "支店コード_店番"),
                     accountType=text(r, "口座種別"), accountNumber=text(r, "口座番号"),
                     accountHolder=text(r, "口座名義"), **stamps(r))
                for r in tables["口座"]]

    charges = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_利用料金管理ID"),
                    studentLegacyId=num(r, "kf_生徒管理ID"),
                    materialLegacyId=num(r, "kf_教材管理ID"),
                    billingLegacyId=num(r, "kf_請求データ管理ID"),
                    useDate=date(r, "利用日"), chargeKind=text(r, "種類"),
                    itemName=text(r, "名称"), category=text(r, "カテゴリ"),
                    amount=num(r, "金額"), paymentMethod=text(r, "支払方法"),
                    status=text(r, "ステータス"), paidDate=date(r, "入金日"),
                    billedDate=date(r, "請求データ作成日"),
                    billingFlag=num(r, "請求データ作成_flg") == 1, **stamps(r))
               for r in tables["利用料金"]]

    billings = [dict(fmId=text(r, "主キー"), legacyId=num(r, "kp_請求データ管理ID"),
                     studentLegacyId=num(r, "生徒管理ID"), amount=num(r, "請求金額"),
                     batchStamp=text(r, "請求データ作成日時_照合用"),
                     paymentMethod=text(r, "支払方法"), status=text(r, "ステータス"),
                     fileDate=date(r, "請求ファイル作成日"), **stamps(r))
                for r in tables["請求データ"]]

    # 請求データ作成履歴: the 請求データ column is a container (the generated
    # file); fmptools exports only its reference token ("02", "03", ...).
    batches = [dict(fmId=text(r, "主キー"), containerToken=text(r, "請求データ"),
                    **stamps(r)) for r in tables["請求データ作成履歴"]]

    out = dict(source="月謝管理.fmp12 (Claris FileMaker sample app 0118, 株式会社Pepo)",
               courses=courses, materials=materials, students=students,
               accounts=accounts, charges=charges, billings=billings, batches=batches)
    with open(dst, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
        f.write("\n")
    for k, v in out.items():
        if isinstance(v, list):
            print(f"{k}: {len(v)}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
