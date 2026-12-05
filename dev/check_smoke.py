#!/usr/bin/env python3
"""Assertions over the smoke.json written by dev/gui/gui_smoke (run-gui.sh)."""
import json
import sys

log = json.load(open(sys.argv[1], encoding="utf-8"))
fails = 0


def check(name, ok, detail=""):
    global fails
    print(("PASS " if ok else "FAIL ") + name + ("" if ok else f" -- {detail}"))
    fails += 0 if ok else 1


steps = [e["step"] for e in log]
check("smoke ran to the end", "done" in steps, steps)

done = next((e for e in log if e["step"] == "done"), {"windows": []})
titles = [w["title"] for w in done["windows"]]
for t in ["月謝管理", "生徒", "コース/月謝", "教材", "利用明細", "請求データ作成履歴"]:
    check(f"window open: {t}", t in titles, titles)
check("second 利用明細 click reuses the window", titles.count("利用明細") == 1, titles)
check("all windows in one process", len({w["process"] for w in done["windows"]
                                        if w["title"] != "" and "エクスプローラー" not in w["title"]
                                        and "Explorer" not in w["title"]}) == 1, done["windows"])

shots = [e for e in log if e["step"] == "shot"]
check("every window captured", len(shots) == 7, [s["name"] for s in shots])
for s in shots:
    check(f"window fits the form canvas: {s['name']}", s["window"] == s["canvas"],
          f"window {s['window']} canvas {s['canvas']}")

ch = next((s for s in shots if s["name"] == "利用明細"), None)
expected = "合計：51件 ( 未設定：4件　現金支払：15件　口座振込：32件 / 未請求：26件　未入金：25件　入金済：0件　NG：0件 )"
check("利用明細 summary on screen = original screenshot", ch and ch["state"].get("summaryText") == expected,
      ch and ch["state"])
billed = next((e for e in log if e["step"] == "billed"), None)
check("billing flow in the form context", billed and billed["result"]["success"]
      and billed["result"]["charges"] == 22 and billed["result"]["skipped"] == 0, billed)
after = next((s for s in shots if s["name"] == "利用明細_after"), None)
check("after billing: 未請求 4 left (未設定 rows), 未入金 47", after and
      "未請求：4件　未入金：47件" in after["state"].get("summaryText", ""), after and after["state"])
sys.exit(1 if fails else 0)
