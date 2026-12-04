#!/usr/bin/env python3
"""Generate Project/Sources/catalog.4DCatalog (deterministic UUIDs, 4dcatalog skill).

usage: python3 -I dev/make_catalog.py Project/Sources/catalog.4DCatalog

Run once to (re)create the catalog; 4D re-serialises it on the first GUI open,
after which the 4D-written form is the committed source of truth.
"""
import sys
from xml.sax.saxutils import escape

B, L, R, D, T = 1, 4, 6, 8, 14  # Boolean, Longint, Real, Date, Text

STAMPS = [("createdAt", T, "作成情報タイムスタンプ (FileMaker text, verbatim)"),
          ("createdBy", T, "作成者"),
          ("modifiedAt", T, "修正情報タイムスタンプ (FileMaker text, verbatim)"),
          ("modifiedBy", T, "修正者")]

TABLES = [
    ("Courses", "月謝コース", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_月謝コース管理ID"),
        ("name", T, "コース"),
        ("monthlyFee", L, "月謝 (税込)"),
        ("availability", T, "提供状況 (提供中 / 廃止)"),
        ("isClosed", B, "isClosed"),
    ] + STAMPS),
    ("Materials", "教材", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_教材管理ID"),
        ("category", T, "カテゴリ (コース名)"),
        ("name", T, "名称"),
        ("price", L, "金額 (税込)"),
        ("availability", T, "提供状況 (提供中 / 廃止)"),
        ("isClosed", B, "isClosed"),
    ] + STAMPS),
    ("Students", "生徒", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_生徒管理ID"),
        ("name", T, "生徒氏名"),
        ("kana", T, "生徒氏名フリガナ"),
        ("birthDate", D, "生年月日"),
        ("postalCode", T, "郵便番号"),
        ("address", T, "住所"),
        ("phone", T, "電話番号"),
        ("email", T, "メールアドレス"),
        ("joinDate", D, "入会日"),
        ("leaveDate", D, "退会日"),
        ("enrolled", B, "在籍_flg"),
        ("enrollStatus", T, "在籍状況 (在籍 / 退会)"),
        ("paymentMethod", T, "支払方法 (未設定 / 現金 / 口座振込)"),
        ("courseID", L, "kf_月謝コース管理ID resolved to Courses.id"),
        ("courseFmRef", L, "kf_月謝コース管理ID (verbatim legacy token)"),
        ("lastTuitionDate", D, "最終月謝登録日"),
        ("tuitionFlag", B, "月謝登録_flg (selection for bulk tuition registration)"),
    ] + STAMPS),
    ("BankAccounts", "口座", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_口座管理ID"),
        ("studentID", L, "kf_生徒管理ID resolved to Students.id (0 = orphan)"),
        ("studentFmRef", L, "kf_生徒管理ID (verbatim legacy token)"),
        ("bankName", T, "金融機関名"),
        ("bankCode", T, "金融機関コード"),
        ("branchName", T, "支店名"),
        ("branchCode", T, "支店コード_店番"),
        ("accountType", T, "口座種別"),
        ("accountNumber", T, "口座番号"),
        ("accountHolder", T, "口座名義"),
    ] + STAMPS),
    ("Charges", "利用料金", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_利用料金管理ID"),
        ("studentID", L, "kf_生徒管理ID resolved to Students.id"),
        ("studentFmRef", L, "kf_生徒管理ID (verbatim legacy token)"),
        ("materialID", L, "kf_教材管理ID resolved to Materials.id (0 for 月謝)"),
        ("materialFmRef", L, "kf_教材管理ID (verbatim legacy token)"),
        ("billingID", L, "kf_請求データ管理ID resolved to Billings.id (0 = none/orphan)"),
        ("billingFmRef", L, "kf_請求データ管理ID (verbatim legacy token)"),
        ("useDate", D, "利用日"),
        ("chargeKind", T, "種類 (【月謝】 / 【教材】)"),
        ("itemName", T, "名称"),
        ("category", T, "カテゴリ (教材のみ)"),
        ("amount", L, "金額 (税込)"),
        ("paymentMethod", T, "支払方法 (未設定 / 現金 / 口座振込)"),
        ("status", T, "ステータス (未請求 / 未入金 / 入金済 / NG)"),
        ("paidDate", D, "入金日"),
        ("billedDate", D, "請求データ作成日"),
        ("billingFlag", B, "請求データ作成_flg (データ作成 checkbox)"),
    ] + STAMPS),
    ("Billings", "請求データ", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("legacyId", L, "kp_請求データ管理ID"),
        ("studentID", L, "生徒管理ID resolved to Students.id"),
        ("studentFmRef", L, "生徒管理ID (verbatim legacy token)"),
        ("batchID", L, "BillingBatches.id of the run that created it (0 = unknown)"),
        ("amount", L, "請求金額"),
        ("batchStamp", T, "請求データ作成日時_照合用"),
        ("paymentMethod", T, "支払方法"),
        ("status", T, "ステータス"),
        ("fileDate", D, "請求ファイル作成日"),
    ] + STAMPS),
    ("BillingBatches", "請求データ作成履歴", [
        ("fmId", T, "主キー (original FileMaker UUID, provenance)"),
        ("containerToken", T, "請求データ (container reference token; file content not exported)"),
        ("fileName", T, "generated file name"),
        ("csvText", T, "generated billing file (CSV, UTF-8)"),
        ("recordCount", L, "number of billing rows in the file"),
        ("totalAmount", L, "sum of 請求金額"),
    ] + STAMPS),
]

# (source table, fk field, destination table, name_Nto1, name_1toN)
RELATIONS = [
    ("Students", "courseID", "Courses", "course", "students"),
    ("BankAccounts", "studentID", "Students", "student", "accounts"),
    ("Charges", "studentID", "Students", "student", "charges"),
    ("Charges", "materialID", "Materials", "material", "charges"),
    ("Charges", "billingID", "Billings", "billing", "charges"),
    ("Billings", "studentID", "Students", "student", "billings"),
    ("Billings", "batchID", "BillingBatches", "batch", "billings"),
]

EXTRA_INDEXES = [("Charges", "status"), ("Charges", "useDate"), ("Students", "kana"),
                 ("Students", "legacyId"), ("Charges", "paymentMethod")]


def uid(prefix, t, f=0):
    return f"{prefix}{t:03d}{f:04d}".ljust(32, "0")


def main(dst):
    tid = {name: i + 1 for i, (name, _, _) in enumerate(TABLES)}
    fid = {}
    out = ['<?xml version="1.0" encoding="UTF-8"?>',
           '<!DOCTYPE base SYSTEM "http://www.4d.com/dtd/2007/base.dtd" >',
           '<base name="FMP_Tuition" uuid="B0000000000000000000000000000000" collation_locale="ja">',
           '\t<schema name="DEFAULT_SCHEMA"/>']
    for name, jp, fields in TABLES:
        t = tid[name]
        out.append(f'\t<table name="{name}" uuid="{uid("A", t)}" id="{t}">')
        out.append(f'\t\t<field name="id" uuid="{uid("F", t, 1)}" type="4" unique="true" '
                   f'autosequence="true" not_null="true" id="1"/>')
        fid[(name, "id")] = 1
        for i, (fname, ftype, comment) in enumerate(fields, start=2):
            fid[(name, fname)] = i
            # never_null: "Map NULL values to blank values" (the structure editor's
            # default). Without it empty Text reads back as Null, even when
            # seeded with "", and Null#"" raises [54] (FINDINGS.md)
            out.append(f'\t\t<field name="{fname}" uuid="{uid("F", t, i)}" type="{ftype}" never_null="true" id="{i}">')
            out.append(f'\t\t\t<field_extra>\n\t\t\t\t<comment format="text">{escape(comment)}</comment>\n\t\t\t</field_extra>')
            out.append('\t\t</field>')
        out.append(f'\t\t<primary_key field_name="id" field_uuid="{uid("F", t, 1)}"/>')
        out.append(f'\t\t<table_extra>\n\t\t\t<comment format="text">{escape(jp)}</comment>\n\t\t</table_extra>')
        out.append('\t</table>')
    for n, (src, fk, dstt, n1, n2) in enumerate(RELATIONS, start=1):
        s, d = tid[src], tid[dstt]
        out.append(f'\t<relation uuid="{uid("D", n)}" name_Nto1="{n1}" name_1toN="{n2}" state="1">')
        out.append('\t\t<related_field kind="source">')
        out.append(f'\t\t\t<field_ref uuid="{uid("F", s, fid[(src, fk)])}" name="{fk}">')
        out.append(f'\t\t\t\t<table_ref uuid="{uid("A", s)}" name="{src}"/>')
        out.append('\t\t\t</field_ref>\n\t\t</related_field>')
        out.append('\t\t<related_field kind="destination">')
        out.append(f'\t\t\t<field_ref uuid="{uid("F", d, 1)}" name="id">')
        out.append(f'\t\t\t\t<table_ref uuid="{uid("A", d)}" name="{dstt}"/>')
        out.append('\t\t\t</field_ref>\n\t\t</related_field>')
        out.append('\t</relation>')

    def index(table, field, unique, itype):
        t, f = tid[table], fid[(table, field)]
        out.append(f'\t<index kind="regular" unique_keys="{"true" if unique else "false"}" '
                   f'uuid="{uid("C", t, f)}" type="{itype}">')
        out.append(f'\t\t<field_ref uuid="{uid("F", t, f)}" name="{field}">')
        out.append(f'\t\t\t<table_ref uuid="{uid("A", t)}" name="{table}"/>')
        out.append('\t\t</field_ref>\n\t</index>')

    for name, _, _ in TABLES:
        index(name, "id", True, 7)
    for src, fk, _, _, _ in RELATIONS:
        index(src, fk, False, 3)
    for table, field in EXTRA_INDEXES:
        index(table, field, False, 7)
    # journal off: a demo database recreated from the seed, and a killed GUI
    # capture run must not leave an integrate-journal prompt behind (4dcli)
    out.append('\t<base_extra>\n\t\t<journal_file journal_file_enabled="false"/>\n\t</base_extra>')
    out.append('</base>')
    with open(dst, "w", encoding="utf-8") as fh:
        fh.write("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
