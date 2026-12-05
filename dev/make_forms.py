#!/usr/bin/env python3
"""Generate every Project/Sources/Forms/<Name>/form.4DForm of FMP_Tuition.

usage: python3 -I dev/make_forms.py Project/Sources/Forms

Forms are generated, object methods are hand-written: patch this script and
regenerate instead of editing a form.4DForm by hand (4dfmp12 skill, step 8).
The look follows the original FileMaker layouts (light blue banner, white
title). Colours are not written into the forms: themify() turns every
palette colour into a CSS class (Project/Sources/styleSheets*.css carries
the light/dark values and the Liquid Glass / Fluent UI rules), because a
colour in the form JSON always beats the stylesheet (4dcss skill). Only the
print form keeps fixed colours and colorScheme "light" (paper is white).
"""
import json
import os
import sys

BLUE = "#AFCFE5"      # banner of the original layouts
INK = "#1A1A1A"
ACCENT = "#3D85C6"    # tile titles / icons
NOTE = "#D9534F"      # red notice line of the 利用明細 layout
GREY = "#6B6B6B"
MENU_BAR = "Menu Bar #1"
# a Date held in a plain Form property shows a 2-digit year with systemShort
# ("26/12/05") while entity-bound dates show "2007/05/25" (4D 21.2 100711)
FORM_DATE = "systemLong blankIfNull"
PANEL_FILL, PANEL_LINE = "#F4F7FA", "#D5DDE5"
DROPDOWN_H = 27  # Liquid Glass draws dropdowns below 27 px flat and square (4dcss)

# palette colour -> CSS class (values per scheme/theme in styleSheets*.css)
STROKE_CLASS = {"#FFFFFF": "onBanner", GREY: "muted", NOTE: "note", ACCENT: "tile"}


def themify(form):
    """replace fixed colours with classes / automatic; screen forms only"""
    form.pop("colorScheme", None)
    form["fluentUI"] = True  # opt-in on Windows, ignored on macOS
    for page in form["pages"]:
        for o in page["objects"].values():
            cls = [c for c in o.get("class", "").split() if c]
            t = o["type"]
            fill, stroke = o.get("fill"), o.get("stroke")
            if t == "rectangle":
                if fill == BLUE:
                    cls.append("banner")
                elif fill == PANEL_FILL:
                    cls.append("panel")
                o.pop("fill", None)
                o.pop("stroke", None)
            elif t == "button":
                if stroke in STROKE_CLASS:
                    cls.append(STROKE_CLASS[stroke])
                elif o.get("style") != "toolbar":
                    cls.append("btn")  # caption colour per theme (face colour differs)
                o.pop("stroke", None)
            else:
                if stroke in STROKE_CLASS:
                    cls.append(STROKE_CLASS[stroke])
                    o.pop("stroke")
                elif stroke == INK or (stroke is None and t in ("text", "input")):
                    o["stroke"] = "automatic"
                if fill == "#FFFFFF":
                    o["fill"] = "automatic"
            if t == "dropdown":
                o["height"] = DROPDOWN_H
            if t == "listbox":
                o["alternateFill"] = "automaticAlternate"
                o["stroke"] = "automatic"
            if cls:
                o["class"] = " ".join(dict.fromkeys(cls))
    return form


def form(title, width, height, objects, events=("onLoad",), method=True, extra=None):
    f = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "windowMinWidth": 0,
        "windowMinHeight": 0,
        "windowMaxWidth": 32767,
        "windowMaxHeight": 32767,
        "rightMargin": 0,
        "bottomMargin": 20,  # 0 put the bottom buttons on the window edge (GUI capture)
        "events": list(events),
        "windowTitle": title,
        "destination": "detailScreen",
        "colorScheme": "light",
        "menuBar": MENU_BAR,
        "width": width,
        "height": height,
        "pages": [{"objects": {}}, {"objects": objects}],
    }
    if method:
        f["method"] = "method.4dm"
    if extra:
        f.update(extra)
    return f


def om(name, events):
    return {"method": f"ObjectMethods/{name}.4dm", "events": events}


def rect(left, top, width, height, fill, stroke="transparent", **kw):
    o = {"type": "rectangle", "left": left, "top": top, "width": width, "height": height,
         "fill": fill, "stroke": stroke}
    o.update(kw)
    return o


def text(left, top, width, height, txt, size=13, color=INK, align="left", bold=False, **kw):
    o = {"type": "text", "left": left, "top": top, "width": width, "height": height,
         "text": txt, "fontSize": size, "stroke": color, "textAlign": align}
    if bold:
        o["fontWeight"] = "bold"
    o.update(kw)
    return o


def label(left, top, width, txt, **kw):
    return text(left, top + 3, width, 18, txt, size=12, color=GREY, align="right", **kw)


def field(left, top, width, source, hint="text", enterable=True, height=24, **kw):
    o = {"type": "input", "left": left, "top": top, "width": width, "height": height,
         "dataSource": source, "dataSourceTypeHint": hint, "fontSize": 13,
         "multiline": "no", "enterable": enterable, "fill": "#FFFFFF", "stroke": INK}
    if hint == "date":
        o["dateFormat"] = "systemShort blankIfNull"
    if not enterable:
        o.update({"focusable": False, "borderStyle": "none", "fill": "transparent"})
    o.update(kw)
    return o


def show(left, top, width, height, source, size=13, color=INK, align="left", bold=False, **kw):
    """read-only dynamic text (non-enterable input, transparent)"""
    o = field(left, top, width, source, enterable=False, height=height, fontSize=size,
              stroke=color, textAlign=align)
    if bold:
        o["fontWeight"] = "bold"
    o.update(kw)
    return o


def button(left, top, width, txt, events=None, name=None, height=28, **kw):
    o = {"type": "button", "left": left, "top": top, "width": width, "height": height,
         "text": txt, "fontSize": 13, "stroke": INK, "focusable": False}
    if name:
        o.update(om(name, events or ["onClick"]))
    o.update(kw)
    return o


def bar_button(left, txt, name, width=110):
    """borderless button on the blue banner (style toolbar: transparent face)"""
    return button(left, 20, width, txt, name=name, height=28, style="toolbar",
                  stroke="#FFFFFF", fontSize=15)


def dropdown(left, top, width, source, **kw):
    o = {"type": "dropdown", "left": left, "top": top, "width": width, "height": 24,
         "dataSource": source, "dataSourceTypeHint": "object", "fontSize": 13}
    o.update(kw)
    return o


def banner(width, title, buttons=(), home=True):
    objs = {
        "bannerBg": rect(0, 0, width, 68, BLUE),
        "bannerTitle": text(width // 2 - 200, 14, 400, 40, title, size=28, color="#FFFFFF", align="center"),
    }
    if home:
        objs["btnHome"] = button(16, 20, 110, "‹  Home", name="btnHome", height=28, style="toolbar",
                                 stroke="#FFFFFF", fontSize=16, textAlign="left")
    x = width - 20 - 120 * len(buttons)
    for name, txt in buttons:
        objs[name] = bar_button(x, txt, name, width=112)
        x += 120
    return objs


def col(name, source, width, header, hint="text", align="left", fmt=None, **kw):
    c = {"name": name, "dataSource": source, "dataSourceTypeHint": hint, "width": width,
         "minWidth": min(width, 40), "truncateMode": "none", "enterable": False,
         "textAlign": align, "header": {"name": "h_" + name, "text": header, "textAlign": align}}
    if hint == "date":
        c["dateFormat"] = "systemShort blankIfNull"
    if fmt:
        c["numberFormat"] = fmt
    c.update(kw)
    return c


def checkcol(name, source, width, header):
    return {"name": name, "dataSource": source, "dataSourceTypeHint": "boolean",
            "controlType": "checkbox", "width": width, "minWidth": width,
            "truncateMode": "none", "enterable": True, "textAlign": "center",
            "header": {"name": "h_" + name, "text": header, "textAlign": "center"}}


def listbox(left, top, width, height, source, columns, name, current=None, selected=None,
            mode="single", events=("onSelectionChange", "onDoubleClick"), row=28):
    total = sum(c["width"] for c in columns)
    assert total <= width - 16, f"{name}: columns {total} > {width - 16}"
    o = {"type": "listbox", "left": left, "top": top, "width": width, "height": height,
         "listboxType": "collection", "dataSource": source, "resizingMode": "legacy",
         "selectionMode": mode, "rowHeight": f"{row}px", "verticalAlign": "middle",
         "fontSize": 13, "hideFocusRing": True, "scrollbarHorizontal": "hidden",
         "columns": columns}
    if current:
        o["currentItemSource"] = current
    if selected:
        o["selectedItemsSource"] = selected
    if events:
        o.update(om(name, list(events)))
    return o


# ---------------------------------------------------------------- forms ---

def home():
    W, H = 1000, 660
    objs = {
        "bannerBg": rect(0, 60, W, 100, BLUE),
        "bannerTitle": text(W // 2 - 200, 82, 400, 56, "月謝管理", size=40, color="#FFFFFF", align="center"),
        "btnClose": button(W - 110, 18, 90, "閉じる", name="btnClose", style="toolbar",
                           stroke=GREY, fontSize=15),
        "btnAbout": button(W - 230, 96, 210, "ⓘ このファイルについて", name="btnAbout",
                           style="toolbar", stroke="#FFFFFF", fontSize=14),
    }
    tiles = [
        ("tileStudents", "生徒", "student", ["生徒情報を登録・管理する", "月謝・購入教材を登録する", "生徒別請求書を作成する"]),
        ("tileCourses", "コース/月謝", "course", ["月謝コースを登録・管理する"]),
        ("tileMaterials", "教材", "material", ["教材を登録・管理する"]),
        ("tileCharges", "利用明細", "ledger", ["月謝・購入教材を登録する", "請求データを作成する"]),
        ("tileBatches", "請求データ作成履歴", "history", ["請求データを確認する"]),
    ]
    TW, TH, GAP = 230, 150, 30
    rows = [tiles[:3], tiles[3:]]
    y = 200
    for row in rows:
        x = (W - (len(row) * TW + (len(row) - 1) * GAP)) // 2
        for name, title, icon, lines in row:
            objs[name] = button(x, y, TW, title, name=name, height=TH, style="bevel",
                                icon=f"/RESOURCES/Images/{icon}.png", iconFrames=1,
                                textPlacement="bottom", stroke=ACCENT, fontSize=18)
            objs[name + "Note"] = text(x + 8, y + TH + 6, TW - 16, 18 * len(lines),
                                       "\n".join("・" + l for l in lines), size=12, color=GREY)
            x += TW + GAP
        y += TH + 64 + 20
    return form("月謝管理", W, H, objs)


def students():
    W, H = 1080, 700
    objs = banner(W, "生徒", [("btnShowAll", "全件表示"), ("btnNew", "新規登録")])
    objs.update({
        "searchLabel": text(20, 84, 100, 20, "クイック検索", size=12, color=GREY),
        "searchBox": field(20, 104, 260, "Form.search", placeholder="氏名・フリガナ・住所・電話",
                           **om("searchBox", ["onDataChange", "onAfterKeystroke"])),
        "statusLabel": text(300, 84, 100, 20, "在籍状況", size=12, color=GREY),
        "ddStatus": dropdown(300, 104, 130, "Form.ddStatus", **om("ddStatus", ["onDataChange"])),
        "courseLabel": text(450, 84, 100, 20, "コース", size=12, color=GREY),
        "ddCourse": dropdown(450, 104, 220, "Form.ddCourse", **om("ddCourse", ["onDataChange"])),
        "payLabel": text(690, 84, 100, 20, "支払方法", size=12, color=GREY),
        "ddPayment": dropdown(690, 104, 140, "Form.ddPayment", **om("ddPayment", ["onDataChange"])),
        "countText": show(850, 106, 210, 20, "Form.countText", size=12, color=GREY, align="right"),
        "studentList": listbox(20, 140, W - 40, H - 160, "Form.students", [
            col("cId", "This.legacyId", 70, "生徒ID", "integer", "right"),
            col("cName", "This.name", 130, "生徒氏名"),
            col("cKana", "This.kana", 170, "フリガナ"),
            col("cCourse", "This.course.name", 190, "コース"),
            col("cFee", "This.course.monthlyFee", 80, "月謝", "number", "right", "###,##0"),
            col("cPay", "This.paymentMethod", 90, "支払方法", align="center"),
            col("cEnroll", "This.enrollStatus", 70, "在籍", align="center"),
            col("cJoin", "This.joinDate", 100, "入会日", "date", "center"),
            col("cLast", "This.lastTuitionDate", 110, "最終月謝登録日", "date", "center"),
        ], "studentList", current="Form.current"),
    })
    return form("生徒", W, H, objs)


def student_detail():
    W, H = 1000, 720
    objs = {
        "bannerBg": rect(0, 0, W, 56, BLUE),
        "bannerTitle": show(20, 12, 600, 32, "Form.title", size=22, color="#FFFFFF"),
        "btnTuition": bar_button(W - 380, "月謝登録", "btnTuition"),
        "btnPurchase": bar_button(W - 260, "教材購入", "btnPurchase"),
        "btnInvoice": bar_button(W - 140, "請求書", "btnInvoice"),
    }
    objs["btnTuition"]["top"] = objs["btnPurchase"]["top"] = objs["btnInvoice"]["top"] = 14
    y0, L, F, step = 76, 20, 130, 32
    rows = [
        ("生徒ID", show, "Form.student.legacyId", 120, "integer"),
        ("生徒氏名", field, "Form.student.name", 300, "text"),
        ("フリガナ", field, "Form.student.kana", 300, "text"),
        ("生年月日", field, "Form.student.birthDate", 140, "date"),
        ("郵便番号", field, "Form.student.postalCode", 140, "text"),
        ("住所", field, "Form.student.address", 330, "text"),
        ("電話番号", field, "Form.student.phone", 200, "text"),
        ("メールアドレス", field, "Form.student.email", 330, "text"),
    ]
    for i, (lab, kind, src, w, hint) in enumerate(rows):
        y = y0 + i * step
        objs[f"lbl{i}"] = label(L, y, F - 30, lab)
        if kind is show:
            objs[f"fld{i}"] = show(L + F - 20, y + 2, w, 22, src)
        else:
            objs[f"fld{i}"] = field(L + F - 20, y, w, src, hint)
    # right column: enrolment
    R, RF = 500, 120
    right = [
        ("コース", "ddCourse"), ("支払方法", "ddPayment"), ("在籍状況", "ddStatus"),
    ]
    for i, (lab, dd) in enumerate(right):
        y = y0 + i * step
        objs[f"rlbl{i}"] = label(R, y, RF - 20, lab)
        objs[dd] = dropdown(R + RF - 10, y, 240, f"Form.{dd}")
    objs["rlbl3"] = label(R, y0 + 3 * step, RF - 20, "入会日")
    objs["fldJoin"] = field(R + RF - 10, y0 + 3 * step, 140, "Form.student.joinDate", "date")
    objs["rlbl4"] = label(R, y0 + 4 * step, RF - 20, "退会日")
    objs["fldLeave"] = field(R + RF - 10, y0 + 4 * step, 140, "Form.student.leaveDate", "date")
    objs["rlbl5"] = label(R, y0 + 5 * step, RF - 20, "最終月謝登録日")
    objs["fldLast"] = show(R + RF - 10, y0 + 5 * step + 2, 140, 22, "Form.student.lastTuitionDate",
                           dataSourceTypeHint="date", dateFormat="systemShort blankIfNull")
    # bank account box
    by = y0 + 6 * step + 4
    objs["acctBox"] = rect(R, by, W - R - 20, 88, PANEL_FILL, PANEL_LINE)
    objs["acctTitle"] = text(R + 10, by + 6, 120, 18, "口座", size=12, color=GREY, bold=True)
    objs["acctBank"] = field(R + 10, by + 28, 150, "Form.account.bankName", placeholder="金融機関名")
    objs["acctBankCode"] = field(R + 166, by + 28, 60, "Form.account.bankCode", placeholder="コード")
    objs["acctBranch"] = field(R + 232, by + 28, 120, "Form.account.branchName", placeholder="支店名")
    objs["acctBranchCode"] = field(R + 358, by + 28, 60, "Form.account.branchCode", placeholder="店番")
    objs["ddAcctType"] = dropdown(R + 10, by + 58, 80, "Form.ddAcctType")
    objs["acctNumber"] = field(R + 96, by + 58, 110, "Form.account.accountNumber", placeholder="口座番号")
    objs["acctHolder"] = field(R + 212, by + 58, 206, "Form.account.accountHolder", placeholder="口座名義（カナ）")
    # charges of the student (portal)
    ly = 372
    objs["chargesTitle"] = text(20, ly, 300, 20, "利用明細", size=13, bold=True)
    objs["chargesSum"] = show(330, ly, W - 350, 20, "Form.chargesSum", size=12, color=GREY, align="right")
    objs["chargeList"] = listbox(20, ly + 24, W - 40, 230, "Form.charges", [
        col("cUse", "This.useDate", 100, "利用日", "date", "center"),
        col("cKind", "This.chargeKind", 70, "種類", align="center"),
        col("cItem", "This.itemName", 260, "利用内容"),
        col("cAmount", "This.amount", 100, "金額", "number", "right", "###,##0"),
        col("cPay", "This.paymentMethod", 100, "支払方法", align="center"),
        col("cStatus", "This.status", 90, "ステータス", align="center"),
        col("cBilled", "This.billedDate", 110, "請求データ作成日", "date", "center"),
        col("cPaid", "This.paidDate", 100, "入金日", "date", "center"),
    ], "chargeList", current="Form.currentCharge", events=None)
    by2 = H - 48
    objs["btnDelete"] = button(20, by2, 100, "削除", name="btnDelete")
    objs["msgText"] = show(140, by2 + 4, 500, 20, "Form.message", size=12, color=NOTE)
    objs["btnCancel"] = button(W - 240, by2, 100, "閉じる", action="cancel")
    objs["btnSave"] = button(W - 120, by2, 100, "保存", name="btnSave")
    return form("生徒", W, H, objs)


def master(title, W, H, list_cols, editor, source):
    """Courses / Materials: list + editor pane (the original layouts register
    new rows through global entry fields above the list)"""
    objs = banner(W, title, [("btnShowAll", "全件表示")])
    lw = 620
    objs["countText"] = show(20, 84, lw, 20, "Form.countText", size=12, color=GREY)
    objs["itemList"] = listbox(20, 108, lw, H - 128, source, list_cols, "itemList",
                               current="Form.current", events=("onSelectionChange",))
    x = lw + 40
    objs["editBox"] = rect(x, 108, W - x - 20, 300, PANEL_FILL, PANEL_LINE)
    objs["editTitle"] = show(x + 16, 118, 300, 22, "Form.editTitle", size=14, bold=True)
    y = 156
    for i, (lab, kind, src, w) in enumerate(editor):
        objs[f"elbl{i}"] = text(x + 16, y, 120, 18, lab, size=12, color=GREY)
        if kind == "dropdown":
            objs[src] = dropdown(x + 16, y + 20, w, f"Form.{src}")
        else:
            objs[f"efld{i}"] = field(x + 16, y + 20, w, src, kind)
        y += 52
    objs["btnNew"] = button(x + 16, 360, 90, "新規", name="btnNew")
    objs["btnDelete"] = button(x + 114, 360, 90, "削除", name="btnDelete")
    objs["btnSave"] = button(x + 212, 360, 90, "保存", name="btnSave")
    objs["msgText"] = show(x, 420, W - x - 20, 40, "Form.message", size=12, color=NOTE)
    objs["msgText"]["multiline"] = "yes"
    return form(title, W, H, objs)


def courses():
    return master("コース/月謝", 1000, 600, [
        col("cName", "This.name", 260, "コース"),
        col("cFee", "This.monthlyFee", 110, "月謝（税込）", "number", "right", "###,##0"),
        col("cAvail", "This.availability", 90, "提供状況", align="center"),
        col("cCount", "This.students.length", 120, "在籍者", "integer", "right"),
    ], [("コース名", "text", "Form.edit.name", 280),
        ("月謝（税込）", "integer", "Form.edit.monthlyFee", 140),
        ("提供状況", "dropdown", "ddAvail", 140)], "Form.items")


def materials():
    return master("教材", 1000, 600, [
        col("cCat", "This.category", 180, "カテゴリ"),
        col("cName", "This.name", 220, "名称"),
        col("cPrice", "This.price", 100, "金額（税込）", "number", "right", "###,##0"),
        col("cAvail", "This.availability", 80, "提供状況", align="center"),
    ], [("カテゴリ", "text", "Form.edit.category", 280),
        ("名称", "text", "Form.edit.name", 280),
        ("金額（税込）", "integer", "Form.edit.price", 140),
        ("提供状況", "dropdown", "ddAvail", 140)], "Form.items")


def charges():
    W, H = 1280, 800
    objs = banner(W, "利用明細", [("btnShowAll", "全件表示"), ("btnPurchase", "教材購入"),
                                 ("btnTuition", "月謝登録")])
    objs.update({
        "notice": text(20, 80, 760, 20, "ステータスが未請求の場合、請求データを作成できます。支払方法を設定してください。",
                       size=14, color=NOTE),
        "searchBox": field(W - 300, 76, 280, "Form.search", placeholder="クイック検索のキーワードを入力",
                           **om("searchBox", ["onDataChange", "onAfterKeystroke"])),
        "monthLabel": text(20, 104, 60, 18, "利用年月", size=12, color=GREY),
        "ddMonth": dropdown(20, 122, 130, "Form.ddMonth", **om("ddMonth", ["onDataChange"])),
        "kindLabel": text(166, 104, 60, 18, "種類", size=12, color=GREY),
        "ddKind": dropdown(166, 122, 110, "Form.ddKind", **om("ddKind", ["onDataChange"])),
        "payLabel": text(292, 104, 80, 18, "支払方法", size=12, color=GREY),
        "ddPayFilter": dropdown(292, 122, 120, "Form.ddPayFilter", **om("ddPayFilter", ["onDataChange"])),
        "statusLabel": text(428, 104, 80, 18, "ステータス", size=12, color=GREY),
        "ddStatusFilter": dropdown(428, 122, 120, "Form.ddStatusFilter", **om("ddStatusFilter", ["onDataChange"])),
        "checkedText": show(20, 154, 300, 20, "Form.checkedText", size=12, color=GREY),
        "summaryText": show(330, 154, W - 350, 20, "Form.summaryText", size=12, color=GREY, align="right"),
    })
    objs["chargeList"] = listbox(20, 180, W - 40, 480, "Form.charges", [
        checkcol("cFlag", "This.billingFlag", 80, "データ作成"),
        col("cUse", "This.useDate", 100, "利用日", "date", "center"),
        col("cKana", "This.student.kana", 150, "フリガナ"),
        col("cName", "This.student.name", 110, "生徒氏名"),
        col("cKind", "This.chargeKind", 70, "種類", align="center"),
        col("cItem", "This.itemName", 220, "利用内容"),
        col("cAmount", "This.amount", 110, "金額（税込）", "number", "right", "###,##0"),
        col("cPay", "This.paymentMethod", 90, "支払方法", align="center"),
        col("cStatus", "This.status", 84, "ステータス", align="center"),
        col("cPaid", "This.paidDate", 100, "入金日", "date", "center"),
        col("cBilled", "This.billedDate", 110, "データ作成日", "date", "center"),
    ], "chargeList", current="Form.current", selected="Form.selected", mode="multiple",
        events=("onSelectionChange", "onDoubleClick", "onDataChange"))
    y = 672
    objs["editBox"] = rect(20, y, W - 40, 40, PANEL_FILL, PANEL_LINE)
    objs["editLabel"] = text(32, y + 11, 150, 18, "選択した明細を変更：", size=12, color=GREY)
    objs["ddPayEdit"] = dropdown(186, y + 8, 120, "Form.ddPayEdit")
    objs["ddStatusEdit"] = dropdown(316, y + 8, 110, "Form.ddStatusEdit")
    objs["paidLabel"] = text(440, y + 11, 50, 18, "入金日", size=12, color=GREY)
    objs["paidEdit"] = field(492, y + 8, 190, "Form.paidEdit", "date", dateFormat=FORM_DATE)
    objs["btnApply"] = button(694, y + 6, 110, "変更を適用", name="btnApply")
    objs["btnDelete"] = button(W - 150, y + 6, 110, "明細を削除", name="btnDelete")
    by = H - 60
    objs["btnCheckAll"] = button(20, by, 110, "全選択", name="btnCheckAll", height=32)
    objs["btnClearAll"] = button(140, by, 130, "全選択クリア", name="btnClearAll", height=32)
    objs["msgText"] = show(290, by + 6, 620, 22, "Form.message", size=13, color=NOTE)
    objs["btnBilling"] = button(W - 240, by, 220, "請求データ作成", name="btnBilling", height=32,
                                fontWeight="bold")
    return form("利用明細", W, H, objs)


def tuition_register():
    W, H = 900, 640
    objs = {
        "bannerBg": rect(0, 0, W, 56, BLUE),
        "bannerTitle": text(20, 12, 400, 32, "月謝登録", size=22, color="#FFFFFF"),
        "intro": text(20, 70, W - 40, 36,
                      "チェックした在籍中の生徒に、指定した利用日で月謝（コースの月謝・生徒の支払方法）を登録します。\n同じ月に月謝が登録済みの生徒は登録されません。",
                      size=12, color=GREY),
        "dateLabel": text(20, 118, 60, 18, "利用日", size=12, color=GREY),
        "useDate": field(80, 114, 190, "Form.useDate", "date", dateFormat=FORM_DATE),
        "checkedText": show(290, 116, 300, 20, "Form.checkedText", size=12, color=GREY),
        "studentList": listbox(20, 150, W - 40, H - 230, "Form.students", [
            checkcol("cFlag", "This.tuitionFlag", 60, "登録"),
            col("cName", "This.name", 120, "生徒氏名"),
            col("cKana", "This.kana", 160, "フリガナ"),
            col("cCourse", "This.course.name", 190, "コース"),
            col("cFee", "This.course.monthlyFee", 80, "月謝", "number", "right", "###,##0"),
            col("cPay", "This.paymentMethod", 90, "支払方法", align="center"),
            col("cLast", "This.lastTuitionDate", 120, "最終月謝登録日", "date", "center"),
        ], "studentList", current="Form.current", events=("onDataChange",)),
        "btnCheckAll": button(20, H - 64, 100, "全選択", name="btnCheckAll"),
        "btnClearAll": button(130, H - 64, 120, "全選択クリア", name="btnClearAll"),
        "msgText": show(20, H - 30, W - 40, 20, "Form.message", size=12, color=NOTE),
        "btnCancel": button(W - 240, H - 64, 100, "キャンセル", action="cancel"),
        "btnRegister": button(W - 120, H - 64, 100, "登録", name="btnRegister"),
    }
    return form("月謝登録", W, H, objs)


def material_purchase():
    W, H = 560, 330
    objs = {
        "bannerBg": rect(0, 0, W, 56, BLUE),
        "bannerTitle": text(20, 12, 400, 32, "教材購入", size=22, color="#FFFFFF"),
        "lblStudent": label(20, 80, 90, "生徒"),
        "ddStudent": dropdown(120, 80, 300, "Form.ddStudent", **om("ddStudent", ["onDataChange"])),
        "lblMaterial": label(20, 116, 90, "教材"),
        "ddMaterial": dropdown(120, 116, 400, "Form.ddMaterial", **om("ddMaterial", ["onDataChange"])),
        "lblDate": label(20, 152, 90, "利用日"),
        "useDate": field(120, 152, 190, "Form.useDate", "date", dateFormat=FORM_DATE),
        "lblInfo": label(20, 190, 90, "金額・支払方法"),
        "info": show(120, 190, 400, 22, "Form.info"),
        "msgText": show(20, 236, W - 40, 20, "Form.message", size=12, color=NOTE),
        "btnCancel": button(W - 240, H - 50, 100, "キャンセル", action="cancel"),
        "btnRegister": button(W - 120, H - 50, 100, "登録", name="btnRegister"),
    }
    return form("教材購入", W, H, objs)


def batches():
    W, H = 1100, 720
    objs = banner(W, "請求データ作成履歴", [("btnSaveFile", "ファイル保存")])
    objs["countText"] = show(20, 80, 500, 20, "Form.countText", size=12, color=GREY)
    objs["batchList"] = listbox(20, 104, 520, 300, "Form.batches", [
        col("cAt", "This.createdAt", 150, "作成日時", align="center"),
        col("cCount", "This.recordCount", 50, "件数", "integer", "right"),
        col("cTotal", "This.totalAmount", 110, "請求金額合計", "number", "right", "###,##0"),
        col("cFile", "This.fileLabel", 190, "請求ファイル"),
    ], "batchList", current="Form.current", events=("onSelectionChange",))
    objs["billTitle"] = text(560, 80, 300, 20, "請求データ", size=13, bold=True)
    objs["billingList"] = listbox(560, 104, W - 580, 300, "Form.billings", [
        col("bId", "This.legacyId", 60, "ID", "integer", "right"),
        col("bName", "This.student.name", 120, "生徒氏名"),
        col("bPay", "This.paymentMethod", 90, "支払方法", align="center"),
        col("bAmount", "This.amount", 100, "請求金額", "number", "right", "###,##0"),
        col("bDate", "This.fileDate", 110, "ファイル作成日", "date", "center"),
    ], "billingList", events=None)
    objs["csvTitle"] = text(20, 420, 400, 20, "請求ファイル（CSV）", size=13, bold=True)
    objs["csvText"] = {"type": "input", "left": 20, "top": 444, "width": W - 56, "height": H - 464,  # the scroll bar is drawn outside the width (+16)
                       "dataSource": "Form.csvText", "dataSourceTypeHint": "text", "enterable": False,
                       "multiline": "yes", "scrollbarVertical": "automatic", "fontFamily": "Menlo",
                       "fontSize": 12, "fill": "#FFFFFF", "stroke": INK, "borderStyle": "solid"}
    return form("請求データ作成履歴", W, H, objs)


def invoice():
    W, H = 760, 640
    objs = {
        "bannerBg": rect(0, 0, W, 56, BLUE),
        "bannerTitle": text(20, 12, 400, 32, "生徒別請求書", size=22, color="#FFFFFF"),
        "issue": show(W - 260, 18, 240, 22, "Form.head.issueDate", color="#FFFFFF", align="right"),
        "name": show(20, 72, 400, 30, "Form.head.studentName", size=22, bold=True),
        "kana": show(20, 104, 400, 20, "Form.head.kana", size=12, color=GREY),
        "postal": show(20, 128, 400, 20, "Form.head.postal", size=12),
        "addr": show(20, 148, 500, 20, "Form.head.address", size=12),
        "course": show(440, 104, 300, 20, "Form.head.courseName", size=12, align="right"),
        "totalLabel": text(440, 128, 120, 20, "ご請求金額", size=13, color=GREY, align="right"),
        "total": show(560, 124, 180, 28, "Form.head.totalText", size=18, bold=True, align="right"),
        "lineList": listbox(20, 184, W - 40, H - 260, "Form.lines", [
            col("cUse", "This.useDate", 110, "利用日", "date", "center"),
            col("cKind", "This.chargeKind", 70, "種類", align="center"),
            col("cItem", "This.itemName", 260, "内容"),
            col("cStatus", "This.status", 90, "ステータス", align="center"),
            col("cAmount", "This.amount", 140, "金額（税込）", "number", "right", "###,##0"),
        ], "lineList", events=None),
        "msgText": show(20, H - 44, 380, 20, "Form.message", size=12, color=NOTE),
        "btnCancel": button(W - 260, H - 50, 100, "閉じる", action="cancel"),
        "btnPdf": button(W - 140, H - 50, 120, "PDFに保存", name="btnPdf"),
    }
    return form("生徒別請求書", W, H, objs)


def invoice_print():
    """print form: header 0-230, detail 230-252, footer 252-340 (pt)"""
    L, W = 50, 495
    objs = {
        "pTitle": text(L, 30, W, 34, "請　求　書", size=24, align="center", bold=True),
        "pIssue": show(L + W - 220, 72, 220, 18, "Form.issueDate", size=11, align="right"),
        "pName": show(L, 92, 300, 26, "Form.studentName", size=16, bold=True),
        "pKana": show(L, 118, 260, 16, "Form.kana", size=10, color=GREY),
        "pPostal": show(L, 136, 300, 16, "Form.postal", size=10),
        "pAddr": show(L, 152, 320, 16, "Form.address", size=10),
        "pSchool": show(L + W - 180, 100, 180, 18, "Form.school", size=12, align="right"),
        "pCourse": show(L + W - 220, 120, 220, 16, "Form.courseName", size=10, align="right"),
        "pLead": text(L, 176, 300, 16, "下記の通りご請求申し上げます。", size=10),
        "pHeadLine": {"type": "line", "left": L, "top": 226, "width": W, "height": 0, "stroke": INK},
        "pH1": text(L, 208, 90, 16, "利用日", size=10, bold=True),
        "pH2": text(L + 90, 208, 60, 16, "種類", size=10, bold=True),
        "pH3": text(L + 150, 208, 210, 16, "内容", size=10, bold=True),
        "pH4": text(L + 360, 208, 50, 16, "状態", size=10, bold=True),
        "pH5": text(L + 410, 208, 85, 16, "金額", size=10, bold=True, align="right"),
        # detail
        "dUse": show(L, 233, 90, 16, "Form.useDate", size=10),
        "dKind": show(L + 90, 233, 60, 16, "Form.kind", size=10),
        "dItem": show(L + 150, 233, 210, 16, "Form.itemName", size=10),
        "dStatus": show(L + 360, 233, 50, 16, "Form.status", size=10),
        "dAmount": show(L + 410, 233, 85, 16, "Form.amountText", size=10, align="right"),
        # footer
        "fLine": {"type": "line", "left": L, "top": 258, "width": W, "height": 0, "stroke": INK},
        "fLabel": text(L + 250, 268, 110, 20, "合計（税込）", size=12, bold=True, align="right"),
        "fTotal": show(L + 360, 266, 135, 22, "Form.totalText", size=13, bold=True, align="right"),
        "fNote": text(L, 300, W, 16, "お支払方法：口座振込の方は指定口座からの振替、現金の方は教室窓口でお支払いください。",
                      size=9, color=GREY),
    }
    f = form("請求書", 595, 340, objs, events=(), method=False,
             extra={"destination": "detailPrinter", "markerHeader": 230, "markerBody": 252,
                    "markerBreak": 252, "markerFooter": 340})
    return f


def about():
    W, H = 560, 380
    objs = {
        "bannerBg": rect(0, 0, W, 56, BLUE),
        "bannerTitle": text(20, 12, 400, 32, "このファイルについて", size=22, color="#FFFFFF"),
        "body": show(20, 72, W - 40, 250, "Form.body", size=13),
        "btnOk": button(W - 120, H - 48, 100, "閉じる", action="cancel"),
    }
    objs["body"]["multiline"] = "yes"
    return form("このファイルについて", W, H, objs)


FORMS = {
    "Home": home, "Students": students, "StudentDetail": student_detail, "Courses": courses,
    "Materials": materials, "Charges": charges, "TuitionRegister": tuition_register,
    "MaterialPurchase": material_purchase, "Batches": batches, "Invoice": invoice,
    "InvoicePrint": invoice_print, "About": about,
}


def main(root):
    for name, fn in FORMS.items():
        d = os.path.join(root, name)
        os.makedirs(d, exist_ok=True)
        f = fn()
        if name != "InvoicePrint":
            f = themify(f)
        with open(os.path.join(d, "form.4DForm"), "w", encoding="utf-8") as fh:
            json.dump(f, fh, ensure_ascii=False, indent="\t")
            fh.write("\n")
        print("wrote", name)


if __name__ == "__main__":
    main(sys.argv[1])
